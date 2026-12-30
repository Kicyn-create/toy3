# toy3 · 福气小羊 HarmonyOS 多端项目

toy3 是福气小羊智能陪伴玩具的 HarmonyOS 多端应用集合。当前仓库包含三个可以分别在 DevEco Studio 打开的工程。

| 子项目 | 设备与使用者 | 功能入口 |
|---|---|---|
| apps/phone | 手机 · 家长 | 陪伴总览、玩偶遥控、成长管理、守护规则和设备设置 |
| apps/watch | 手表 · 儿童 | 小羊表盘、玩偶遥控、亲子留言、习惯打卡和求助演练 |
| apps/pc | PC · 家长 | 家庭控制中心、AI 工作台、协同调度、成长数据与设备联调 |

## 打开工程

在 DevEco Studio 中分别打开 apps/phone、apps/watch 或 apps/pc。每个目录都包含独立的 AppScope、entry 模块和构建配置。根目录保留原先的综合体验工程 D:\toy3。

## 在 Windows 上编译和测试

安装 DevEco Studio 和 HarmonyOS 26.0.1 SDK 后，在仓库根目录用 PowerShell 运行：

```powershell
.\scripts\check-apps.ps1
```

可用 `-Apps watch` 只检查手表端，或用 `-Studio 'D:\DevEco Studio'` 指定安装目录。脚本会安装依赖、编译 Debug 应用和 ohosTest 测试包，检查应用包名、设备类型、入口、麦克风权限和 ArkTS 字节码，并运行 Hypium 本地单元测试。

- 未签名应用包位于 `apps/<端>/entry/build/default/outputs/default/entry-default-unsigned.hap`。
- 本地测试结果位于 `apps/<端>/entry/.test/default/intermediates/test/coverage_data/test_result.txt`。每端覆盖打卡计数、模拟控制、诊断、接续和双语配网步骤。
- 设备测试需在 DevEco Studio 中配置签名并连接匹配的设备或模拟器，然后运行 `entry/src/ohosTest`。这些用例检查已安装应用的包名、设备类型和权限声明。录音授权、实际播放及页面切换仍需在设备上验证。

另可运行 `node scripts/check-voice.cjs`，用模拟接口检查三端的录音权限、异常清理、保存顺序和回放取消。该脚本使用 DevEco 自带的 TypeScript 转译器，自定义安装目录时请先将 `DEVECO_SDK_HOME` 设为对应的 `sdk` 目录。

## 工程状态

ArkTS 和 ArkUI 客户端可以独立构建。硬件状态、BLE/MQTT 通信、AI 对话及跨设备同步仍需接入设备协议与服务后联调。当前界面中的演示数据会标为示例或模拟。

## 仓库安全

只提交源代码和项目配置。DevEco 缓存、本机 SDK 路径、构建产物和聊天归档不纳入仓库。访问令牌、密码及签名文件不得提交。
