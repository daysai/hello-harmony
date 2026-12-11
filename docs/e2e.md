# 端到端测试

设备上的界面流程放在 `entry/src/ohosTest`，用 Hypium 和 `@kit.TestKit` 驱动已安装的应用。本地单测 `entry/src/test` 只覆盖 2048 规则和口令函数，不代替这里的设备测试。

最近一次在 Mate 90 Pro 模拟器（`127.0.0.1:5555`，HarmonyOS 7.0 / API 26）上跑通：`Tests run: 3, Failure: 0, Error: 0, Pass: 3`。日期是 2026-12-11。

## 用例

入口是 `entry/src/ohosTest/ets/test/List.test.ets`，它加载 `Ability.test.ets` 和 `AppFlow.test.ets`。`TestAbility` 在 `onCreate` 里调用 `Hypium.hypiumTest`。

| 套件 | 用例 | 在验什么 |
| --- | --- | --- |
| `ActsAbilityTest` | `assertContain` | 测试框架本身能跑起来 |
| `AppFlow` | `opens the game from home and returns` | 首页进 2048，四个方向和「重新开始」都会改变棋盘，再回首页 |
| `AppFlow` | `rejects an empty or wrong passcode and accepts the secret` | 空口令、错口令、带空格的正确口令 |

正确口令是 `芝麻开开开门`（`Passcode.ets` 里的 `SECRET_PHRASE`）。校验前会 `trim`，所以前后空格仍然算通过。错口令用「芝麻开门」。

页面上给测试用的 id：

| id | 页面 |
| --- | --- |
| `home-game-link`、`home-passcode-link` | 首页 |
| `game-score`、`game-score-value`、`game-up`、`game-down`、`game-left`、`game-right`、`game-restart`、`game-back` | 2048 |
| `tile-行-列` | 2048 棋盘。只有有数字的格子会出现在控件树里，空格子当空字符串 |
| `passcode-input`、`passcode-submit`、`password-back` | 口令页 |

口令失败文案：「还没念口令呢，门当然不会开。」配「大门紧锁」；「口令不对，门纹丝不动。再想一想那句咒语？」。成功文案：「大门已开启」和「门开了！今天的惊喜已经在门口等你啦。」

## 先决条件

1. DevEco Studio 已打开本工程，模拟器或真机在 `hdc list targets` 里是 Connected。
2. `File > Project Structure > Signing Configs` 里给 `default` 做了自动签名。材料写在 `.sign/sign-config.json5`，证书在 `~/.ohos/config`。这个文件含本机路径和加密口令，不要提交。
3. `local.properties` 里有 `sdk.dir`，指向 DevEco 自带 SDK。该文件已被 git 忽略。

命令里用 DevEco 自带的 Node 和 hdc：

```bash
export DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk
export PATH="/Applications/DevEco-Studio.app/Contents/tools/node/bin:$DEVECO_SDK_HOME/default/openharmony/toolchains:$PATH"
```

下面的命令都在仓库根目录执行。hdc 路径随上面的 `PATH` 生效。

## 打包、安装、运行

签名配置生效后，`SignHap` 会生成 `entry-default-signed.hap` 和 `entry-ohosTest-signed.hap`。日志里如果出现 `Will skip sign`，说明 `.sign/sign-config.json5` 没被读到，装上去会失败。

```bash
HVIGOR=/Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw.js

node "$HVIGOR" --mode module -p module=entry@default -p product=default -p buildMode=debug \
  assembleHap --no-daemon

node "$HVIGOR" --mode module -p module=entry@ohosTest -p product=default -p buildMode=debug \
  assembleHap --no-daemon

hdc install -r entry/build/default/outputs/default/entry-default-signed.hap
hdc install -r entry/build/default/outputs/ohosTest/entry-ohosTest-signed.hap
hdc shell aa force-stop com.example.mytestapplication
hdc shell aa test -b com.example.mytestapplication -m entry_test \
  -s unittest OpenHarmonyTestRunner -s timeout 150000
```

成功时输出里有：

```text
OHOS_REPORT_RESULT: stream=Tests run: 3, Failure: 0, Error: 0, Pass: 3, Ignore: 0
TestFinished-ResultCode: 0
```

`OHOS_REPORT_STATUS_CODE: 0` 表示该条通过，`-1` 表示失败。失败行里的 `stream=` 和 `stack=` 会指向 `AppFlow.test.ets` 的行号。

换过签名证书后再安装，会报 `install sign info inconsistent`（code `9568332`）。先卸掉旧包，再把两个 hap 都装回去：

```bash
hdc uninstall com.example.mytestapplication
```

只装测试包不够，`entry_test` 是 feature 模块，要和主模块 `entry` 装在同一个已签名的 `com.example.mytestapplication` 上。

## 不跑整套测试时怎么抽查

应用已经在前台时，可以用布局和点击复现单条路径。布局坐标是屏幕像素。

```bash
hdc shell aa start -a EntryAbility -b com.example.mytestapplication
hdc shell uitest dumpLayout -b com.example.mytestapplication
hdc shell uitest uiInput click <x> <y>
hdc shell uitest uiInput inputText <x> <y> '芝麻开门'
hdc shell uitest uiInput keyEvent 2054
```

`2054` 是 Enter，口令框的 `onSubmit` 会走校验。`2` 是返回键。`dumpLayout` 的结果在设备 `/data/local/tmp/layout_*.json`，用 `hdc file recv` 拉回来看 `id` 和 `text`。

抽查 2048 时看 `game-score-value` 和 `tile-*`。同一行两个 2 向左会合成 4，分数从 0 变成 4。空格子没有 `tile-*` 节点。

## 写新用例时注意

这些是这次把测试跑稳时碰到的行为，改页面或改测试时还会再遇到。

- `aa start` 不会清空页面栈。用例开头如果已经停在 2048 或口令页，要按返回键直到出现 `home-game-link`。`openEntry` 里已经做了最多 4 次。
- `findComponent` / `waitForComponent` 找不到时返回 `null`，不是 `undefined`。要同时判断，否则 `click()` 会报 `Cannot read property click of null`。
- 键盘弹出后，布局里经常只剩输入框和返回键，`passcode-submit` 点不到。输入后用 Enter（`2054`）提交。
- 棋盘 `ForEach` 的 key 必须带上格子里的数字（现在是 `` `${rowIndex}:${row.join(',')}` `` 和 `` `${rowIndex}-${colIndex}-${value}` ``）。key 只有行列号时，点击已经生效，但格子文本不刷新，日志是 `ForEachNode skip mark dirty`。
- 分数文本要在界面里直接读 `this.score`。把 `this.score.toString()` 传进 `@Builder` 参数时，最高分会变，当前分数会停在 0。
- 不要用 `aa start -D` 做功能验证，进程会停在等调试器，布局是空的。

## 横屏

横屏规则在 [landscape.md](landscape.md)。这台 SDK 的 `uitest uiInput` 没有转屏命令，用模拟器实例转：

```bash
EMULATOR=/Applications/DevEco-Studio.app/Contents/tools/emulator/Emulator
"$EMULATOR" -instance 'Mate 90 Pro' -path "$HOME/.Huawei/Emulator/deployed" -rotation right
"$EMULATOR" -instance 'Mate 90 Pro' -path "$HOME/.Huawei/Emulator/deployed" -rotation left
```

`right` 从竖屏转到横屏，`left` 转回竖屏。上面的 `aa test` 在竖屏跑。横屏只看布局：首页两张卡片并列，2048 的棋盘和方向键同屏，口令输入框在水晶球右侧。
