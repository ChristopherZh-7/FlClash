<div align="center">

<img src="assets/images/icon.png" alt="FlClash" width="88">

# FlClash (Windows Enhanced Edition)

A Windows desktop proxy client built on [FlClash](https://github.com/chen08209/FlClash) and [mihomo (Clash.Meta)](https://github.com/MetaCubeX/mihomo), enhanced with multi-listener ports, a multi-profile outbound pool, TUN-free process routing, AI app routing, and Routa-style desktop workflows.

**English** · [简体中文](README_zh_CN.md)

[![Release](https://img.shields.io/github/v/release/ChristopherZh-7/FlClash?style=flat-square&label=release)](https://github.com/ChristopherZh-7/FlClash/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/ChristopherZh-7/FlClash/total?style=flat-square&logo=github)](https://github.com/ChristopherZh-7/FlClash/releases)
[![License](https://img.shields.io/github/license/ChristopherZh-7/FlClash?style=flat-square)](LICENSE)

[Features](#features) · [Download](#download) · [Quick Start](#quick-start) · [Process Routing](#process-routing-service) · [Build from Source](#build-from-source)

</div>

---

## Highlights Over Upstream FlClash

| Capability | Description |
| --- | --- |
| **Multi-Listeners** | Run multiple independent `Mixed` (HTTP + SOCKS5), `HTTP`, and `SOCKS5` ports simultaneously. Each listener has its own routing mode, outbound node/group, custom port rules, System Proxy binding, and live traffic/latency stats. |
| **Multi-Profile Outbound Pool** | Load your primary profile and all extra profiles into a single mihomo core at once (`[Profile] Node`), with automatic Fake-IP and DNS protection so extra profiles test and connect reliably. |
| **Process Routing (No TUN)** | Route individual Windows apps to any Mixed/SOCKS5 listener without a virtual TUN adapter, powered by `FlClashProcSvc` (WFP + ProxyBridge + WinDivert). |
| **AI Apps Routing** | Auto-detect installed **ChatGPT / Codex**, **Claude**, **Cursor**, and **Antigravity** apps, assign dedicated listeners/nodes with fail-closed protection, and launch directly. |
| **Routa-Style Desktop UI** | Centered floating modal dialogs with fixed headers/footers and top-bar search, a wide 4-column node picker with profile pills and collapsible `Proxy group` / `Proxies`, and automatic listener startup on launch. |

## Features

### 1. Multi-Listeners (Independent Proxy Ports)
- **Default + Custom Listeners**: Create as many `Mixed`, `HTTP`, or `SOCKS5` listeners as needed on separate ports, with optional LAN access.
- **Per-Port Routing Modes**:
  - **Follow Profile**: Follow the primary profile's rule engine.
  - **Fixed Node**: Send all traffic on this port to a specific proxy or proxy group.
  - **Rule Split**: Route through a chosen outbound with optional **Bypass Private & China IP** and ordered per-port `DOMAIN-SUFFIX` / `DOMAIN` / `IP-CIDR` rules (`Direct`, `Proxies`, `REJECT`).
- **System Proxy Binding**: Assign Windows System Proxy to any enabled Mixed listener directly from its card.
- **Live Telemetry & Auto-Run**: Real-time `Running` / `Stopped` / `Port Busy` status badges, per-listener latency probe, upload/download throughput, and cumulative traffic counters. Auto-run is enabled by default so configured listeners start immediately when the app opens.

### 2. Multi-Profile Outbound Pool
- **Concurrent Profiles**: Keep your primary profile's rules while making groups and nodes from every additional profile immediately selectable across all listeners, process rules, and AI apps.
- **Automatic Extra-Profile DNS Protection**: Extra profiles' server hostnames and `proxy-provider` domains are automatically appended to `dns.fake-ip-filter` and routed via `dns.proxy-server-nameserver-policy` away from loopback/primary-only resolvers—eliminating Fake-IP (`198.18.0.x`) timeouts on extra profiles.
- **Safe Profile Deletion Guard**: Prevents deleting any profile currently referenced by an enabled listener (listing the active listeners that depend on it), and cleanly strips promoted prefixes when deleting an unused primary profile.

### 3. Process Routing Without TUN
- Route specific Windows programs to any IPv4 `Mixed` or `SOCKS5` listener (or direct/block) without enabling TUN mode.
- Match processes by executable name or full path, inspect active routed flows in real time, and manage the Windows helper service (`FlClashProcSvc`) and WFP filters straight from the UI.

### 4. AI Apps Detection & Quick Bind
- Built-in catalog (`assets/data/ai-apps.json`) for **ChatGPT / Codex**, **Claude**, **Cursor**, and **Antigravity**.
- Automatically detects Microsoft Store packages and standard desktop installations, binds their process families to a chosen listener/node with `Block`-on-fault protection, and offers one-click launch.

### 5. Desktop UI & Node Picker
- **Routa-Style Node Picker Modal**: Wide fixed-height centered modal featuring search, latency sort, batch & single-node delay test, profile filter pills (`All Groups` + each profile), collapsible `Proxy group` and `Proxies` sections, and a 4-column node card grid.
- **Non-Overlapping Centered Modals**: Desktop sheets open as centered floating modals with a fixed solid header, top-bar search, clipped internal scrolling, and fixed bottom actions.
- **Full FlClash Capabilities**: Built-in config editor, override scripts, custom rules/groups, live Connections / Requests / DNS Queries / Logs, WebDAV & local backup, dynamic light/dark themes, system tray, and global hotkeys.

## Download

Get the latest build from [GitHub Releases](https://github.com/ChristopherZh-7/FlClash/releases/latest):

| Platform | Asset | Notes |
| --- | --- | --- |
| Windows 10 / 11 (x64) | `FlClash-<version>-windows-x64-setup.exe` | Standard Windows installer (Inno Setup, bilingual EN/ZH) with Start Menu & optional Desktop shortcut, plus automatic service/WFP cleanup on uninstall. |
| Windows 10 / 11 (x64) | `FlClash-<version>-windows-x64-portable.zip` | Zero-install portable bundle including Flutter app, mihomo core (`FlClashCore.exe`), helper service, `flclash-procsvc.exe`, `ProxyBridgeCore.dll`, `WinDivert`, and GeoIP/GeoSite/ASN databases. |
| Checksums | `SHA256SUMS.txt` | Verify installer or archive integrity before running. |

Verify downloads in PowerShell:

```powershell
Get-FileHash .\FlClash-v0.1-windows-x64-setup.exe, .\FlClash-v0.1-windows-x64-portable.zip -Algorithm SHA256
```

Run the installer (`setup.exe`), or unzip the portable archive to any writable directory (for example `D:\Tools\FlClash`) and run `FlClash.exe`.

## Quick Start

1. **Import Profiles**: Open **Profiles** and add one or more Clash/mihomo subscriptions or local YAML files. The primary profile supplies rules for *Follow Profile*, while all extra profiles automatically join the shared outbound pool.
2. **Configure Listeners**: Open **Listeners**. The default Mixed listener (`127.0.0.1:7890`) starts automatically on launch. Add extra ports, click any outbound label to open the node picker modal, and optionally click **System Proxy** on the listener you want Windows apps to use.
3. **Set Up Process Routing or AI Apps (Optional)**:
   - Open **Process Routing**, enable **Process Capture** (installs `FlClashProcSvc` once via UAC), and add rules binding executables to any Mixed/SOCKS5 listener.
   - Or open **AI Apps** to auto-detect ChatGPT / Claude / Cursor / Antigravity and bind them in one click.
4. **Monitor & Troubleshoot**: Use **Dashboard**, **Connections**, **Requests**, **DNS Queries**, and **Logs** to inspect real-time routing and delays.

## Process Routing Service

Process routing runs via the `FlClashProcSvc` Windows service built on [ProxyBridge](https://github.com/InterceptSuite/ProxyBridge) and [WinDivert](https://github.com/basil00/WinDivert):

- **Install / Uninstall**: Managed directly inside **Process Routing** in the UI (prompts for UAC elevation only when installing, uninstalling, or cleaning WFP filters).
- **Manual CLI Cleanup / Uninstall** (Administrator PowerShell):

```powershell
.\flclash-procsvc.exe --cleanup
.\flclash-procsvc.exe --uninstall
```

- **Notes**:
  - Target listeners for process routing must be IPv4 `Mixed` or `SOCKS5` listeners (for example `127.0.0.1:7890`); HTTP-only and IPv6 listeners are not supported for process capture.
  - Some antivirus tools may flag or quarantine `WinDivert64.sys` / `WinDivert.dll`. Add an exclusion for the extracted folder if capture fails to start.

## Architecture

| Directory | Stack | Responsibility |
| --- | --- | --- |
| `lib/` | Flutter / Dart / Riverpod | Desktop UI, multi-listener management, multi-profile pool, centered modals, node picker, AI Apps, Process Routing UI |
| `core/` | Go + mihomo (`Clash.Meta`) | Multi-profile config merging, extra-profile DNS protection, multi-listener runtime stats, core IPC |
| `plugins/rust_api/` | Rust + `flutter_rust_bridge` | Native Windows integration, `FlClashProcSvc` IPC client, AI app detection, process enumeration |
| `services/procsvc/` | Rust (`flclash-procsvc.exe`) | LocalSystem Windows service managing WFP filters and ProxyBridge/WinDivert traffic redirection |
| `third_party/proxybridge/` | C (`ProxyBridgeCore.dll`) | WinDivert-backed TCP/UDP per-process relay engine |

## Build from Source

Prerequisites on Windows x64:
- [Flutter](https://docs.flutter.dev/get-started/install) 3.50+
- [Go](https://go.dev/dl/) 1.25+ & MinGW-w64 (GCC) for `FlClashCore.exe`
- [Rust](https://rustup.rs/) (MSVC toolchain) & Visual Studio C++ Build Tools for `rust_api.dll`, `FlClashHelperService.exe`, `flclash-procsvc.exe`, and `ProxyBridgeCore.dll`
- [Node.js](https://nodejs.org/) (for fetching WinDivert)

```powershell
git clone --recursive https://github.com/ChristopherZh-7/FlClash.git
cd FlClash

# 1. Fetch WinDivert & build ProxyBridgeCore.dll
node tool/procsvc/fetch-windivert.mjs
powershell -ExecutionPolicy Bypass -File tool/procsvc/build-proxybridge.ps1

# 2. Build the process-routing Windows service
cargo build --release --manifest-path services/procsvc/Cargo.toml

# 3. Build FlClash for Windows
flutter pub get
flutter build windows --release --dart-define=APP_ENV=stable
```

### Running Checks

```powershell
# Go core checks & tests
go vet ./core/...
go test -v -count=1 ./core

# Rust checks & tests
cargo test --manifest-path services/procsvc/Cargo.toml
cargo test --manifest-path plugins/rust_api/rust/Cargo.toml

# Flutter static analysis & widget/unit tests
flutter analyze
flutter test test/views/routa_features_widget_test.dart test/common/multi_profile_test.dart test/common/listener_config_test.dart
```

## Acknowledgements

- Upstream client: [chen08209/FlClash](https://github.com/chen08209/FlClash)
- Proxy core: [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo)
- Multi-listener, process-routing & desktop workflow inspiration: [ChristopherZh-7/Routa](https://github.com/ChristopherZh-7/Routa)
- Process-routing components: [ProxyBridge](https://github.com/InterceptSuite/ProxyBridge) & [WinDivert](https://github.com/basil00/WinDivert)

## License

This project is licensed under the [GPL-3.0 License](LICENSE). Third-party components retain their respective licenses (see [`third_party/proxybridge/LICENSE`](third_party/proxybridge/LICENSE) and [`third_party/proxybridge/UPSTREAM.md`](third_party/proxybridge/UPSTREAM.md)).
