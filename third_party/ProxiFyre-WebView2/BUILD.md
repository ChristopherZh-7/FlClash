# ARM64 WebView2 routing for FlClash Apps 0.3.3.5

The adjacent archive contains the complete modified ProxiFyre 2.11.0 source, including the upstream ndisapi dependency at fc03ee7b42775cf3b109edd71d291fde0577c8ae. The original license is in LICENSE. This package changes socksify.dll only. Changes are in netlib/src/proxy/flclash_webview.h, netlib/src/proxy/socks_local_router.h and netlib/src/log/log.h.

Use the upstream Release ARM64 project with Visual Studio 2022 v143, C++/CLI, .NET Framework 4.8.1, Windows SDK 10.0.26100.0, Microsoft GSL 4.2.0 and Boost 1.87.0. The build uses MSVC 14.44.35207. The commands below assume a native ARM64 Visual Studio developer shell with GSL and Boost in INCLUDE, the framework SDK in LIB and the .NET Framework ARM64 runtime in LIBPATH. Run from the extracted ProxiFyre source root with PowerShell.

```powershell
$fx="$env:windir\Microsoft.NET\FrameworkArm64\v4.0.30319"
$common=@('/nologo','/c','/utf-8','/std:c++20','/permissive','/D_CRT_RAND_S','/D_LIB','/D_ENABLE_EXTENDED_ALIGNED_STORAGE','/DNDEBUG','/DUNICODE','/D_UNICODE','/DPROXIFYRE_VERSION=2.11.0','/MD','/O2','/W3')
$libs=@('Iphlpapi.lib','ws2_32.lib','Advapi32.lib','Dnsapi.lib','Secur32.lib','Crypt32.lib','Tdh.lib','kernel32.lib','user32.lib','ole32.lib','shell32.lib','uuid.lib','oleaut32.lib')
cl.exe /nologo /c /std:c++17 /D_LIB /DUNICODE /D_UNICODE /DNDEBUG /MD /O2 /EHsc external\ndisapi\ndisapi\ndisapi.cpp
cl.exe @common /clr "/AI$fx" socksify\AssemblyInfo.cpp socksify\Socksifier.cpp
cl.exe @common /EHsc /DFLCLASH_NO_SOURCE_PATHS socksify\socksify_unmanaged.cpp
link.exe /NOLOGO /DLL /MACHINE:ARM64 /OUT:socksify.dll /DYNAMICBASE /NXCOMPAT /OPT:REF /OPT:ICF /INCREMENTAL:NO ndisapi.obj socksify_unmanaged.obj Socksifier.obj AssemblyInfo.obj @libs
```

Supply the rebuilt socksify.dll to installer/Build.ps1. Use the supplied AppRouter files for the rest of ProxiFyre. Do not package an existing user's app-config.json. To check rule selection without opening a driver, copy webview_check.cpp into the source root, compile with the common arguments above plus /EHsc /Isocksify and link it with ndisapi.obj and the same system libraries. Run the test with the PID of the WhatsApp WebView2 network process and the PIDs of unrelated WebView2 processes as successive arguments. The check reads process ancestry and connection ownership without changing networking.

The regular rule is evaluated first. With the app's normal console configuration, only a live, resolved msedgewebview2.exe owner can inherit a rule. The matcher follows up to six live WebView2 ancestors to the first non-WebView2 host, checking session and creation timestamps and preserving direct exclusions. It does not add a general rule for shared webviews. If the parent is gone or inaccessible, the connection stays unmatched.
