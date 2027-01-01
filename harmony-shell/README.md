# Agent Platform — HarmonyOS（鸿蒙）适配

## 三条路径的现状

| 路径 | 状态 | 说明 |
|---|---|---|
| HarmonyOS 2 ~ 4.x（兼容安卓的鸿蒙） | **已可用，无需改动** | 直接安装现有 `AgentPlatform-android.apk`，鸿蒙会走安卓兼容层运行 |
| HarmonyOS NEXT（纯血鸿蒙）· 浏览器 | **已可用** | 电脑端开启服务后，手机浏览器访问 `http://<电脑IP>:8766/m.html`，可通过「添加到桌面」生成图标（PWA manifest 已配好） |
| HarmonyOS NEXT · 原生 HAP | **已通过 CLI 真实构建，产出 unsigned HAP；签名需 DevEco GUI 一键生成** | 见下方步骤 |

## 本机 CLI 构建（已验证可用）

环境：DevEco Studio 26.0.1（SDK API 26，hvigor 6.26）。

```bash
cd harmony-shell
"/f/huawei/DevEco Studio/tools/ohpm/bin/ohpm.bat" install --all --registry https://ohpm.openharmony.cn/ohpm/
export DEVECO_SDK_HOME="F:\\huawei\\DevEco Studio\\sdk"
export PATH="/f/huawei/DevEco Studio/tools/node:$PATH"
"/f/huawei/DevEco Studio/tools/hvigor/bin/hvigorw.bat" --mode module -p product=default assembleHap --no-daemon
```

产物：`entry/build/default/outputs/default/entry-default-unsigned.hap`（约 111 KB）。

## 签名安装（必须，NEXT 真机不装 unsigned 包）

1. DevEco Studio 打开本目录；
2. `File > Project Structure > Signing Configs` 勾选 Automatically generate（登录华为开发者账号自动生成调试证书）；
3. 菜单 `Build > Build Hap(s)/APP(s) > Build Hap(s)`，产物变为 `entry-default-signed.hap`；
4. 手机开发者模式 → `hdc install entry-default-signed.hap` 或 DevEco 直接 Run。

## 关键配置（踩坑记录）

- 根 `oh-package.json5` 与 `hvigor/hvigor-config.json5` **都必须**带 `"modelVersion": "6.0.0"`（缺一即报 00303024）；
- `compatibleSdkVersion` 用新版格式 `"26.0.1"`，**不带** `(26)` 后缀；
- products 里不能写 `targets`（targets 只在 module 级 build-profile）；
- API 26 中混合内容枚举是 `MixedMode.All`（不是旧文档的 MixedContentMode.AlwaysAllow）；
- **rawfile 必须放 `entry/src/main/resources/rawfile/`**（新版工具链从 resources 下取，`src/main/rawfile` 会报 10904333 资源不存在）。

## 工程说明

- `bundleName`: `com.wy.agentplatform`，版本 1.0.4；
- `entry/src/main/ets/pages/Index.ets`：ArkWeb 加载 `resources/rawfile/index.html`（即移动端完整页面），
  放行混合内容与本地存储，注入 `AgentPlatformHarmony/1.0.4` UA 标识；
- 前端 `isShell` 已识别 `resource://` 协议与该 UA，鸿蒙壳内不会注册 Service Worker，
  服务器地址需在设置页手动填写（与 iOS/Android 壳一致）；
- 权限仅申请 `ohos.permission.INTERNET` 与 `GET_NETWORK_INFO`。

## 同步移动端页面

桌面端 `wwwroot/m.html` 更新后：

```bash
cp ../wwwroot/m.html entry/src/main/resources/rawfile/index.html
```
