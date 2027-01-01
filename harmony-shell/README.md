# Agent Platform — HarmonyOS（鸿蒙）适配

## 三条路径的现状

| 路径 | 状态 | 说明 |
|---|---|---|
| HarmonyOS 2 ~ 4.x（兼容安卓的鸿蒙） | **已可用，无需改动** | 直接安装现有 `AgentPlatform-android.apk`，鸿蒙会走安卓兼容层运行 |
| HarmonyOS NEXT（纯血鸿蒙）· 浏览器 | **已可用** | 电脑端开启服务后，手机浏览器访问 `http://<电脑IP>:8766/m.html`，可通过「添加到桌面」生成图标（PWA manifest 已配好） |
| HarmonyOS NEXT · 原生 HAP | **源码就绪，需 DevEco Studio 构建签名** | 本目录为 ArkTS Stage 模型工程，见下方构建步骤 |

## 为何本机不能直接出 HAP

- HAP 编译需要 **DevEco Studio 5.x / hvigor + HarmonyOS SDK**（本机未安装）；
- NEXT 真机安装强制要求 **AGC 签名证书**（需登录华为开发者账号，DevEco 可自动生成调试证书）。

## 用 DevEco Studio 构建（一次即可）

1. 安装 DevEco Studio 5.x（含 SDK），首次启动登录华为开发者账号；
2. `File > Open` 打开本目录 `harmony-shell`；
3. `File > Project Structure > Signing Configs` 勾选 Automatically generate（自动生成调试签名）；
4. 菜单 `Build > Build Hap(s)/APP(s) > Build Hap(s)`；
5. 产物在 `entry/build/default/outputs/default/entry-default-signed.hap`；
6. 手机开启开发者模式后，用 `hdc install` 或 DevEco 直接运行安装。

## 工程说明

- `bundleName`: `com.wy.agentplatform`，版本 1.0.4；
- `entry/src/main/ets/pages/Index.ets`：ArkWeb 加载 `rawfile/index.html`（即移动端完整页面），
  放行混合内容与本地存储，注入 `AgentPlatformHarmony/1.0.4` UA 标识；
- 前端 `isShell` 已识别 `resource://` 协议与该 UA，鸿蒙壳内不会注册 Service Worker，
  服务器地址需在设置页手动填写（与 iOS/Android 壳一致）；
- 权限仅申请 `ohos.permission.INTERNET` 与 `GET_NETWORK_INFO`。

## 同步移动端页面

桌面端 `wwwroot/m.html` 更新后：

```bash
cp ../wwwroot/m.html entry/src/main/rawfile/index.html
```
