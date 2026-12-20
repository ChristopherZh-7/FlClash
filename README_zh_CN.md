<div align="center">

<img src="assets/images/icon.png" alt="FlClash" width="88">

# FlClash（Windows 增强版）

基于 [FlClash](https://github.com/chen08209/FlClash) 与 [mihomo（Clash.Meta）](https://github.com/MetaCubeX/mihomo) 深度增强的 Windows 桌面代理客户端，融合多监听器端口、多配置共享节点池、免 TUN 进程分流、AI 应用自动识别分流与 Routa 风格桌面交互。

[English](README.md) · **简体中文**

[![Release](https://img.shields.io/github/v/release/ChristopherZh-7/FlClash?style=flat-square&label=release)](https://github.com/ChristopherZh-7/FlClash/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/ChristopherZh-7/FlClash/total?style=flat-square&logo=github)](https://github.com/ChristopherZh-7/FlClash/releases)
[![License](https://img.shields.io/github/license/ChristopherZh-7/FlClash?style=flat-square)](LICENSE)

[核心增强](#相比原版-flclash-的核心增强) · [下载使用](#下载) · [快速上手](#快速上手) · [进程分流服务](#进程分流服务) · [从源码构建](#从源码构建)

</div>

---

## 相比原版 FlClash 的核心增强

| 增强能力 | 说明 |
| --- | --- |
| **多监听器独立端口** | 同时运行默认端口与多个自定义 `Mixed`（HTTP + SOCKS5）、`HTTP`、`SOCKS5` 监听端口；每个端口独立配置分流模式、出口节点/代理组、端口规则、系统代理绑定，实时展示状态、延迟与流量。 |
| **多配置共享节点池** | 主配置与全部附加配置同时加载进单一 mihomo 核心（自动加 `[配置名]` 前缀），内置附加配置 Fake-IP 与 DNS 保护，彻底解决附加订阅测速 Timeout 问题。 |
| **ProxyRouter 风格统一「应用」页** | 支持添加 **Windows 本机任意已安装应用**（开始菜单桌面程序、Microsoft Store/MSIX 商店应用、注册表安装项、运行中程序或浏览任意 `.exe`），自动识别主程序与同目录伴生子进程、提取原生高清图标、展示实时上传/下载/连接数并支持卡片内一键切换出口。 |
| **按应用分流（x64 WinDivert + ARM64 ProxiFyre）** | Windows x64 使用 `FlClashProcSvc`（WFP + ProxyBridge + WinDivert）实现免 TUN 进程接管；此 ARM64 测试版内置 ProxiFyre，可配合 Windows Packet Filter 按应用接管。 |
| **AI 应用快捷推荐** | 折叠式推荐区内置 **ChatGPT / Codex**、**Claude**、**Cursor**、**Antigravity**、**OpenCode**、**Windsurf**、**Trae**，支持故障防泄漏保护（Block）与一键添加/启动。 |
| **Routa 风格桌面体验** | 桌面端采用居中悬浮弹框（固定顶栏、顶栏搜索、内部独立滚动、固定底栏，不遮挡内容）、4 列宽幅选节点弹窗（支持配置分组筛选、折叠策略组/节点、延迟排序与测速），以及启动即自动运行监听。 |

## 功能详述

### 1. 多监听器（Listeners）
- **多端口并行监听**：默认 `127.0.0.1:7890`（Mixed）与任意数量自定义 `Mixed` / `HTTP` / `SOCKS5` 端口同时运行，支持独立控制局域网共享（Allow LAN）。
- **三种端口路由模式**：
  - **跟随配置（Follow Profile）**：沿用主配置的完整分流规则。
  - **固定节点（Fixed Node）**：该端口所有流量固定走选定节点或策略组。
  - **规则分流（Rule Split）**：支持勾选**绕过局域网与中国大陆 IP**，并可按顺序添加端口专属 `DOMAIN-SUFFIX` / `DOMAIN` / `IP-CIDR` 规则（`Direct` / `Proxies` / `REJECT`）。
- **灵活绑定系统代理**：可在任意已开启的 Mixed 监听器卡片上一键切换 Windows 系统代理指向。
- **实时状态与开箱即用**：清晰区分 `运行中`、`已停止` 与 `端口被占用`，卡片内实时展示节点延迟、上传/下载速率与累计流量；默认开启 `autoRun`，打开软件即可用。

### 2. 多配置节点池（Profiles）
- **全配置节点共存**：主配置负责默认规则，其余所有配置中的策略组和节点自动带 `[配置名]` 命名空间合入同一核心，可在任意监听器、进程分流规则和 AI 应用中自由混选。
- **附加配置 DNS / Fake-IP 自动保护**：核心在合并附加配置时自动收集其所有节点服务器与 `proxy-provider` 域名，写入 `dns.fake-ip-filter`，并在主配置使用回环或私有 `proxy-server-nameserver` 时通过 `proxy-server-nameserver-policy` 为附加配置域名路由至干净 DNS，避免 `198.18.0.x` Fake-IP 超时。
- **安全删除保护**：当某个配置正被任意已开启的监听器占用时，禁止删除并提示占用该配置的监听器名称；安全删除未占用的主配置时自动清理晋升配置的旧前缀引用。

### 3. 统一「应用」分流中心（ProxyRouter 风格）
- **添加本机任意应用**：点击「应用」页右上角 `+`，自动扫描开始菜单桌面程序、Microsoft Store / MSIX 商店应用、系统安装目录与运行中应用，支持搜索、按来源筛选，也可直接浏览任意 `.exe`。
- **整应用自动匹配伴生进程**：按应用安装目录自动收集主程序与同目录辅助子进程（如 `Antigravity.exe` + `language_server.exe`、`ChatGPT.exe` + `Codex.exe`、`OpenCode.exe` + `opencode-cli.exe`），不再需要手动逐个抓进程；随时可在卡片编辑中微调进程列表。
- **原生图标、实时流量与一键切出口**：每张应用卡片显示真实 Windows 图标、运行状态灯、实时 **上传 / 下载 / 连接数**、故障防泄漏开关与卡片内一键出口下拉菜单（默认代理 / 指定节点 / 多端口监听 / 直连 / 阻断）。
- **AI 应用推荐区**：折叠推荐区内置 [ai-apps.json](assets/data/ai-apps.json)，覆盖 **ChatGPT / Codex**、**Claude**、**Cursor**、**Antigravity**、**OpenCode**、**Windsurf**、**Trae**，一键加入卡片并支持快捷启动。
- **x64 & ARM64 双架构支持**：x64 端支持免 TUN `FlClashProcSvc` 接管与实时 Flows 查看，ARM64 测试版提供「切换到仅应用」，需要先安装驱动。

### 5. 桌面端界面与选节点体验
- **宽幅居中选节点弹窗**：固定尺寸居中悬浮弹框，顶部集成搜索框、延迟排序、批量测速与配置分组筛选胶囊（全部分组 + 各配置）；配置内 `Proxy group` 与 `Proxies` 默认折叠，展开后以 Routa 风格 4 列卡片网格展示延迟与选中状态。
- **稳定不遮挡的居中弹框**：桌面端所有二级表单与选择页统一改为居中悬浮圆角弹框，顶栏固定、搜索内置顶栏、内容区裁剪独立滚动、底部按钮固定，不再出现侧滑栏挤压或内容穿透遮挡 `×` / 搜索框的情况。
- **完整保留 FlClash 基础能力**：订阅管理、内置 YAML 编辑器、覆写脚本、实时连接/请求/DNS/日志、WebDAV 与本地备份恢复、浅色/深色/动态取色主题、托盘菜单与全局快捷键。

## 下载

前往 [GitHub Releases](https://github.com/ChristopherZh-7/FlClash/releases/latest) 下载最新版本：

| 平台 | 文件 | 说明 |
| --- | --- | --- |
| Windows 10 / 11 (x64) | `FlClash-<version>-windows-x64-setup.exe` | 标准 Windows x64 安装包（Inno Setup，中英双语向导），支持开始菜单与桌面快捷方式，卸载时自动清理 `FlClashProcSvc` 与助手服务。 |
| Windows 10 / 11 (x64) | `FlClash-<version>-windows-x64-portable.zip` | 免安装绿色 x64 便携包，内置主程序 `FlClash.exe`、`FlClashCore.exe`、助手服务、`flclash-procsvc.exe`、`ProxyBridgeCore.dll`、`WinDivert` 及 GeoIP / GeoSite / ASN 数据库。 |
| Windows 11 (ARM64) | `FlClash-<version>-windows-arm64-setup.exe` | 原生 Windows ARM64 安装包（Inno Setup），内置 Mihomo 按应用分流支持。 |
| Windows 11 (ARM64) | `FlClash-<version>-windows-arm64-portable.zip` | 免安装原生 Windows ARM64 绿色便携包。 |
| 校验文件 | `SHA256SUMS.txt` | 用于校验安装包与压缩包完整性。 |

在 PowerShell 中校验 SHA256：

```powershell
Get-FileHash .\FlClash-v0.3-windows-x64-setup.exe, .\FlClash-v0.3-windows-arm64-setup.exe -Algorithm SHA256
```

直接运行 `setup.exe` 安装，或将便携包解压到任意有写入权限的目录（如 `D:\Tools\FlClash`）双击 `FlClash.exe` 即可运行。

## 快速上手

1. **导入订阅配置**：进入 **配置（Profiles）** 导入一个或多个 Clash / mihomo 订阅。主配置提供“跟随配置”规则，其余配置会自动并入多配置节点池。
2. **管理监听端口**：进入 **监听器（Listeners）**，默认 Mixed 监听器（`127.0.0.1:7890`）打开应用即自动运行；可随时新增端口、点击节点名打开 4 列选节点弹窗切换跨配置节点，或点击卡片上的 **系统代理** 将系统流量切到该端口。
3. **按应用分流（可选）**：
   - 进入 **应用（Apps）**，点击右上角 **+** 添加本机任意桌面/商店/运行中应用（或从底部 **AI 应用推荐** 一键添加）。
   - 开启 **进程接管**（x64 首次弹窗安装 `FlClashProcSvc`，ARM64 依照 ARM64.txt 安装运行库和驱动后选规则模式），即可在每张应用卡片上直接下拉切换出口节点或监听器。
   - ARM64 测试版请在应用卡片上指定具体节点，再点「切换到仅应用」。局域网、普通 DNS、未识别和部分提权进程仍可能直连，无 WFP 防泄漏保护。未安装驱动时，Mihomo 规则仍可处理通过本地代理或 TUN 进入的连接。
4. **查看实时流量与排查**：通过 **仪表盘**、**连接**、**请求**、**DNS 查询** 与 **日志** 实时排查规则命中与节点延迟。

## 进程分流服务

进程分流由 `FlClashProcSvc`（LocalSystem Windows 服务）提供，底层基于 [ProxyBridge](https://github.com/InterceptSuite/ProxyBridge) 与 [WinDivert](https://github.com/basil00/WinDivert)：

- **安装与卸载**：直接在应用内 **进程分流** 页面顶部状态条点击安装、卸载或清理 WFP 过滤器即可（仅在这些操作时请求 UAC 提权）。
- **命令行手动清理 / 卸载**（管理员权限 PowerShell）：

```powershell
.\flclash-procsvc.exe --cleanup
.\flclash-procsvc.exe --uninstall
```

- **注意事项**：
  - 进程分流目标监听器须为 IPv4 的 `Mixed` 或 `SOCKS5` 端口（如 `127.0.0.1:7890`），不支持纯 HTTP 或 IPv6 端口。
  - 部分杀毒软件可能会拦截或隔离 `WinDivert64.sys` / `WinDivert.dll`，如遇接管失败请先检查安全软件隔离区并放行解压目录。

## 架构说明

| 目录 | 技术栈 | 职责 |
| --- | --- | --- |
| `lib/` | Flutter / Dart / Riverpod | 桌面界面、多监听器管理、多配置节点池、居中弹框、选节点弹窗、AI 应用与进程分流前端 |
| `core/` | Go + mihomo (`Clash.Meta`) | 多配置合并、附加配置 Fake-IP/DNS 保护、多监听器实时流量与状态统计、内核通信 |
| `plugins/rust_api/` | Rust + `flutter_rust_bridge` | Windows 原生桥接、`FlClashProcSvc` IPC 客户端、AI 应用检测、本机进程枚举 |
| `services/procsvc/` | Rust (`flclash-procsvc.exe`) | Windows 服务，负责 WFP 过滤管理与 ProxyBridge / WinDivert 进程流量重定向 |
| `third_party/proxybridge/` | C (`ProxyBridgeCore.dll`) | 基于 WinDivert 的按进程 TCP/UDP 转发引擎 |

## 从源码构建

Windows ARM64 v4 版请参阅[安装包构建与验证指南](installer/BUILD.md)及[仅应用分流使用说明](ARM64.txt)。

Windows x64 构建环境依赖：
- [Flutter](https://docs.flutter.dev/get-started/install) 3.50+
- [Go](https://go.dev/dl/) 1.25+ 与 MinGW-w64（GCC，用于编译 `FlClashCore.exe`）
- [Rust](https://rustup.rs/)（MSVC 工具链）与 Visual Studio C++ 生成工具（用于编译 `rust_api.dll`、`FlClashHelperService.exe`、`flclash-procsvc.exe`、`ProxyBridgeCore.dll`）
- [Node.js](https://nodejs.org/)（用于拉取 WinDivert）

```powershell
git clone --recursive https://github.com/ChristopherZh-7/FlClash.git
cd FlClash

# 1. 拉取 WinDivert 并编译 ProxyBridgeCore.dll
node tool/procsvc/fetch-windivert.mjs
powershell -ExecutionPolicy Bypass -File tool/procsvc/build-proxybridge.ps1

# 2. 编译进程分流服务 flclash-procsvc.exe
cargo build --release --manifest-path services/procsvc/Cargo.toml

# 3. 编译 Windows 桌面端
flutter pub get
flutter build windows --release --dart-define=APP_ENV=stable
```

### 运行测试

```powershell
# Go 内核检查与测试
go vet ./core/...
go test -v -count=1 ./core

# Rust 测试
cargo test --manifest-path services/procsvc/Cargo.toml
cargo test --manifest-path plugins/rust_api/rust/Cargo.toml

# Flutter 静态分析与核心单测/组件测试
flutter analyze
flutter test test/views/routa_features_widget_test.dart test/common/multi_profile_test.dart test/common/listener_config_test.dart
```

## 致谢

- 上游项目：[chen08209/FlClash](https://github.com/chen08209/FlClash)
- 代理内核：[MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo)
- 多监听器、进程分流与交互设计参考：[ChristopherZh-7/Routa](https://github.com/ChristopherZh-7/Routa)
- 进程分流底层组件：[ProxyBridge](https://github.com/InterceptSuite/ProxyBridge) 与 [WinDivert](https://github.com/basil00/WinDivert)

## 许可证

本项目基于 [GPL-3.0 协议](LICENSE) 发布。第三方组件保留其原有许可证，详见 [`third_party/proxybridge/LICENSE`](third_party/proxybridge/LICENSE) 与 [`third_party/proxybridge/UPSTREAM.md`](third_party/proxybridge/UPSTREAM.md)。
