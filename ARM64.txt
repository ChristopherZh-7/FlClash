FlClash Apps ARM64 0.3.3.5  |  Windows 11 ARM64

首次安装
运行 FlClash-Apps-ARM64-v5-Setup.exe，点击「安装」。安装程序内含 Microsoft Visual C++ ARM64 14.44.35211 和 Windows Packet Filter ARM64 3.6.2.1，会检查并跳过兼容的已装组件。缺少组件时，Windows 会分别请求管理员确认，网络驱动可能会导致短暂断网。按提示重启即可。应用安装在当前用户的 %LOCALAPPDATA%\Programs\FlClash-Apps-ARM64，系统组件供整机共享。
如有旧版正在运行，请在打开新版前从托盘退出旧版。可从开始菜单打开 FlClash Apps ARM64。无需手动运行 AppRouter 中的程序，无需另装服务。
如果使用便携版，请先完整解压到可写目录。缺少组件时可用安装版，或自行运行 Setup 文件夹中的运行库和驱动。

开始使用
首次使用 FlClash 时需添加自己的可用配置并启动内核。选择「规则」模式。在「应用」中添加要代理的软件，并为这些应用指定实际节点，再开启进程流量抓取。默认代理遵循配置规则，可能直连。
如果出现「切换到仅应用」按钮，点击即可。系统代理和 TUN 均未开启时自动尝试启动。请重新连接选中的应用或退出后再打开。在应用卡片上确认有连接和流量。
仅接管与规则匹配的新连接。按名称匹配时同名程序也会命中，一般子进程需要单列。WebView2 的网络进程可继承其正在运行的宿主应用的规则。未选中的程序、局域网和系统 DNS 默认直连。应用自己设置的代理仍然有效。部分受保护或提权的进程可能直连。本版没有 WFP 断网保护，不支持需认证的代理入口和纯 HTTP 监听器。节点本身需支持所用的目的地址和协议。
WhatsApp 桌面版请保留 WhatsApp.Root.exe 的规则并选择具体节点。无需添加 msedgewebview2.exe，这会影响其他应用。更新后请完全退出 WhatsApp 再重新打开，以建立新连接。正常运行时不再显示接管提示条。
IPv6 修复适用于已指定节点的应用专用端口。对于带可读 TLS 主机名的 IPv6 HTTPS 连接（TCP 443），内核可以把主机名交给所选节点解析。需启用 TLS 嗅探及目标覆盖。保留原来的排除规则，没有可用主机名时保留原地址。不更改系统 IPv6 或 DNS 设置。
若切换失败，请检查驱动、端口、节点和其他同类网络过滤软件。关闭应用分流可停止接管。若需恢复旧版，请从托盘退出当前版本，再打开旧版并恢复原有代理模式。版本共用 FlClash 用户配置。
卸载请从 Windows 设置的「已安装的应用」中选择 FlClash Apps ARM64。卸载会保留订阅、用户设置、运行库和共享驱动。

Windows 11 on ARM64 with .NET Framework 4.8.1
Run FlClash-Apps-ARM64-v5-Setup.exe and choose Install. Setup checks the included Microsoft Visual C++ ARM64 runtime and Windows Packet Filter ARM64 driver. Windows may request administrator approval for each missing dependency. Installing the driver may briefly interrupt networking. Restart if prompted. Exit any older copy from the tray, then open FlClash Apps ARM64 from Start.
Import a working profile, start the core in Rule mode and select a specific node for each app. Enable process capture. Choose Apps only if the button appears. Reconnect the selected applications and check their traffic counters. Existing proxies configured within an app still apply. LAN, system DNS, unidentified connections and some elevated processes may go direct. The app has no fail-closed protection. Uninstalling leaves profiles, the shared driver and the runtime in place.

For WhatsApp Desktop, keep the existing WhatsApp.Root.exe rule and choose a specific node. Fully quit and reopen WhatsApp after the update. Its WebView2 network helper inherits the live host rule. Avoid a global msedgewebview2.exe entry as that would affect other apps. The running-state banner has been removed.

IPv6 HTTPS on dedicated app ports (TCP 443) can use the visible TLS hostname for resolution by the selected proxy. TLS sniffing and destination override must be enabled. Exclusions still apply. The original address is kept if no hostname is available. Windows IPv6 and DNS settings are unchanged.

Build and attribution
Based on FlClash 97c45d9c7ebb60332ccc652b59780acaad50bfac. The ARM64 launcher, plugins and assets are from the installed FlClash 0.3.3. FlClashCore.exe was rebuilt with Go 1.27.5 and a scoped IPv6 routing change. Dart app.so was built with Flutter 3.50.0 / Dart 3.14.0. This is an independent modified build. The outer installer is unsigned. Vendor packages were verified before bundling. Source and license files are supplied separately and in the app folders. The ARM64 socksify.dll is a modified build of ProxiFyre 2.11.0 with WebView2 host matching. The ProxiFyre console package runs with --allow-not-admin and its own NLog.config. The runtime configuration in AppRouter contains local process names and paths. Share the original installer or clean archive only.
https://github.com/wiresock/proxifyre/releases/tag/v2.11.0
https://github.com/wiresock/ndisapi/releases/tag/v3.6.2
https://learn.microsoft.com/en-us/cpp/windows/redistributing-visual-cpp-files
