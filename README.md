# Agent Platform for iPhone

半碗银花工作室 · Agent Platform 的 iOS 客户端（Capacitor 壳 + `m.html` 移动端）。

每次 push 自动由 GitHub Actions（`macos-latest`）构建免签名 `.ipa`：

- 构建产物：Actions 页面 → 最新 run → Artifacts → `AgentPlatform-ipa`
- 打 tag（如 `v1.0.0`）时自动发布到 Releases，可直接下载 `AgentPlatform-iphoneos.ipa`

## 侧载（免开发者账号）

未签名 ipa 需配合签名工具安装：

1. **AltStore / SideStore**：电脑装 AltServer，手机连 USB，用 AltStore 打开 ipa 安装（用普通 Apple ID 签名，7 天需续签一次）。
2. **Sideloadly**：Windows/Mac 工具，拖入 ipa + Apple ID 一键签名安装。
3. **爱思助手**：自签名功能可直接安装 ipa。

安装后首次打开需在 设置 → 通用 → VPN 与设备管理 里信任你的 Apple ID 证书。

## 连接电脑

1. 电脑端运行 AgentPlatform 桌面版（NanUI，端口 8766）。
2. iPhone 与电脑连同一局域网。
3. 打开 App → 输入电脑 IP（如 `http://192.168.0.108:8766`）→ 注册/登录账号 → 扫电脑上的配对二维码（或输 6 位码）解锁电脑。
