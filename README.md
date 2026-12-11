# hello-harmony

一个基于 HarmonyOS ArkTS 的示例应用，包含三个页面：入口首页、2048 小游戏和口令校验页。

## 截图

<table>
  <tr>
    <td width="180" align="center"><img src="docs/screenshots/home.jpg" width="180" height="398" alt="首页"></td>
    <td width="180" align="center"><img src="docs/screenshots/game.jpg" width="180" height="398" alt="2048"></td>
    <td width="180" align="center"><img src="docs/screenshots/passcode.jpg" width="180" height="398" alt="等待口令"></td>
    <td width="180" align="center"><img src="docs/screenshots/passcode-wrong.jpg" width="180" height="398" alt="口令错误"></td>
    <td width="180" align="center"><img src="docs/screenshots/passcode-ok.jpg" width="180" height="398" alt="大门开启"></td>
  </tr>
  <tr>
    <td align="center">首页</td>
    <td align="center">2048</td>
    <td align="center">等待口令</td>
    <td align="center">口令错误</td>
    <td align="center">大门开启</td>
  </tr>
</table>

横屏时三页改成左右排列。尺寸规则见 [docs/landscape.md](docs/landscape.md)。

<table>
  <tr>
    <td width="300" align="center"><img src="docs/screenshots/home-landscape.jpg" width="300" height="136" alt="首页横屏"></td>
    <td width="300" align="center"><img src="docs/screenshots/game-landscape.jpg" width="300" height="136" alt="2048 横屏"></td>
    <td width="300" align="center"><img src="docs/screenshots/passcode-landscape.jpg" width="300" height="136" alt="口令页横屏"></td>
  </tr>
  <tr>
    <td align="center">首页</td>
    <td align="center">2048</td>
    <td align="center">等待口令</td>
  </tr>
</table>

## 功能

- **首页**：卡片式入口，展示各功能模块并提供跳转。
- **2048**：支持滑动手势和方向键操作，合并相同数字方块，记录并持久化最高分。
- **口令页**：输入口令进行校验，演示简单的页面跳转与状态处理。

## 技术栈

- HarmonyOS / ArkTS，Stage 模型
- compileSdkVersion / targetSdkVersion：`26.0.1`
- compatibleSdkVersion：`6.0.0(20)`
- 单元测试：Hypium（`@ohos/hypium`）

## 目录结构

```
.
├── AppScope/                     # 应用级配置与资源
├── entry/                        # 主模块
│   ├── src/main/ets/
│   │   ├── common/               # 业务逻辑（2048 规则、口令校验、横屏尺寸）
│   │   ├── entryability/         # 应用入口 Ability
│   │   └── pages/                # 页面（Index / GamePage / PasswordPage）
│   ├── src/main/resources/       # 资源文件
│   ├── src/test/                 # 本地单元测试
│   └── src/ohosTest/             # 设备侧测试
├── build-profile.json5           # 构建配置
├── hvigorfile.ts                 # 构建脚本入口
└── oh-package.json5              # 依赖声明
```

## 环境要求

- DevEco Studio 6.x
- HarmonyOS SDK 6.0.0(20) 及以上
- Node.js 18+

## 运行

1. 使用 DevEco Studio 打开本目录。
2. 在 `File > Project Structure > Signing Configs` 中配置签名（首次运行可选自动签名）。
3. 选择模拟器或真机，点击 Run 运行 `entry` 模块。

## 测试

- 本地单元测试：`entry/src/test`，在 DevEco Studio 中右键运行 `List.test.ets`。
- 设备侧测试：`entry/src/ohosTest`。打包、安装和复跑步骤见 [docs/e2e.md](docs/e2e.md)。
- 横屏布局：见 [docs/landscape.md](docs/landscape.md)。

## 说明

`local.properties`、`oh_modules`、`.hvigor`、`build` 等本地产物与构建输出不纳入版本管理。
