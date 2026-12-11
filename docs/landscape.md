# 横屏适配

手机竖屏仍是原来的一列布局。窗口宽度大于高度时，三个页面改成横向排列。电视遥控器不在这次范围内。

## 旋转

`entry/src/main/module.json5` 里 `EntryAbility` 的 `orientation` 是 `auto_rotation`。`EntryAbility` 创建窗口后再调用一次 `setPreferredOrientation(AUTO_ROTATION)`，模拟器旋转不依赖控制中心的旋转开关。

## 判断

`entry/src/main/ets/common/WindowLayout.ets`：

- `isWideLayout`：宽和高都大于 0，且宽大于高。
- `landscapeBoardSide`：横屏棋盘边长。先扣掉页面留白，再给方向键留出 230vp，边长取「剩余高度」和「剩余宽度」里较小的那个，并且不小于 120vp。

每个页面在 `aboutToAppear` 读当前屏幕方向，再用根节点的 `onAreaChange` 跟着窗口尺寸更新。

## 三个页面

首页 `Index.ets`：横屏时两张入口卡片并排。标题收成一行、字号 32，说明也收成一行，避免卡片底部被屏幕切掉。竖屏仍是两行标题和上下两张卡片。内容区最大宽度竖屏 560，横屏 960。外面的 `Scroll` 保留。装饰圆点用百分比定位，避免写死竖屏纵坐标。

2048 `GamePage.ets`：横屏左边是正方形棋盘，右边是标题、分数、方向键和「重新开始」。右边放在 `Scroll` 里，矮屏幕上提示文字仍能滑到。胜负遮罩还盖在棋盘上。竖屏布局不改。滑动和这些 id 保持不变：`game-back`、`game-score`、`game-score-value`、`game-up`、`game-down`、`game-left`、`game-right`、`game-restart`、`tile-行-列`。

口令页 `PasswordPage.ets`：横屏左边是缩小到 0.72 倍的水晶球，右边是状态文案、输入框、按钮和提示。竖屏仍是球在上、输入在下。`Enter` 提交不变。id 保持 `password-back`、`passcode-input`、`passcode-submit`。

游戏规则和口令校验没有改。

## 验证

在已连接的模拟器上安装新包后：

```bash
EMULATOR=/Applications/DevEco-Studio.app/Contents/tools/emulator/Emulator
"$EMULATOR" -instance 'Mate 90 Pro' -path "$HOME/.Huawei/Emulator/deployed" -rotation left
hdc shell aa start -a EntryAbility -b com.example.mytestapplication
hdc shell uitest dumpLayout -b com.example.mytestapplication
"$EMULATOR" -instance 'Mate 90 Pro' -path "$HOME/.Huawei/Emulator/deployed" -rotation right
```

`-rotation left` 和 `-rotation right` 各转 90 度。从默认竖屏转一次 `right` 进入横屏，再转一次 `left` 回到竖屏。这台 SDK 的 `uitest uiInput` 没有 `dirc`。

竖屏核对首页、2048、口令页和原来的设备测试。横屏核对：首页两张卡片左右并列；2048 的棋盘和 `game-up` 在同一屏高度里，点方向键棋盘会变；口令页的 `passcode-input` 在水晶球右侧，并且落在屏幕高度内。回到竖屏后再跑 `docs/e2e.md` 里的 `aa test`。

2026-12-11 在 Mate 90 Pro 模拟器上核对过。竖屏首页卡片上下排列，设备测试 `Tests run: 3, Failure: 0, Error: 0, Pass: 3`。横屏首页两张卡片同一行且「立即进入」在屏幕内；2048 点左键后格子移到最左列；口令页空提交出现「大门紧锁」。
