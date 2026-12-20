# FlClash Apps ARM64 installer

This release is a per-user application with two machine-wide shared prerequisites. The installer and uninstaller target the Windows 11 ARM64 .NET Framework 4.8.1 compiler. Use PowerShell 7. Keep a clean copy of the portable ZIP as a build input. The packaged launcher, shared libraries, assets, and third-party programs are reused. The build replaces the native core, ARM64 `socksify.dll` and Dart AOT application. Follow the [WebView2 router build instructions](../third_party/ProxiFyre-WebView2/BUILD.md) and place the rebuilt `socksify.dll` in `dist/` before packaging.

## Build

Initialize both Git submodules at their pinned revisions. The Flutter build hook applies [the IPv6 routing overlay](../core/_overlays/windows-arm64/overlay.json) automatically for Windows ARM64. The standalone Go commands below use the same overlay with Go 1.27.5. When updating the Clash.Meta submodule, compare the overlaid `dispatcher.go` against the new version and retain the `forAppIPv6TLS` call at the start of `TCPSniff`.

In the Flutter project, generate code and a Windows ARM64 release using Flutter 3.50.0 and Dart 3.14.0 with ARM64_PROXY_FIRST=false. Keep the same Flutter engine version as the portable app. Use the resulting data/app.so with this script. Create the destination folder before calling the script.

```powershell
$env:GOOS='windows'
$env:GOARCH='arm64'
$env:CGO_ENABLED='0'
Push-Location core
try {
  go mod verify
  if ($LASTEXITCODE) { throw 'Module verification failed' }
  go test -overlay=_overlays/windows-arm64/overlay.json -mod=readonly -tags=with_gvisor -trimpath -count=1 github.com/metacubex/mihomo/component/sniffer
  if ($LASTEXITCODE) { throw 'Tests failed' }
  go build -overlay=_overlays/windows-arm64/overlay.json -mod=readonly -buildvcs=false -trimpath -tags=with_gvisor '-ldflags=-w -s -X github.com/metacubex/mihomo/constant.Version=v1.19.34' -o ../dist/FlClashCore.exe ./cmd/core
  if ($LASTEXITCODE) { throw 'Core build failed' }
} finally { Pop-Location }
./installer/Build.ps1 -PortableZip ./FlClash-Apps-ARM64-v5.zip -CoreExe ./dist/FlClashCore.exe -RouterDll ./dist/socksify.dll -AppSo ./build/windows/arm64/runner/Release/data/app.so -Destination ./dist
```

The script verifies both prerequisite hashes and Authenticode signatures, builds an uninstaller with a fixed file list, and embeds the app files, vendor packages and file hashes in one installer. Setup is unsigned. The embedded hashes detect corruption. They do not authenticate the outer executable. Sign that executable with your own certificate when publishing.

## Validate

Run the setup executable with /verify to check the OS and embedded files without installing. Exit code 0 indicates success. On an ARM64 QA machine with both dependencies already running, compile the separate test harness from the installer folder.

```powershell
& "$env:windir\Microsoft.NET\FrameworkArm64\v4.0.30319\csc.exe" /nologo /target:exe /platform:anycpu /codepage:65001 /win32manifest:setup.manifest /out:Check.exe Check.cs
./Check.exe ../dist/FlClash-Apps-ARM64-v5-Setup.exe
```

The harness reads actual component status and simulates prerequisite calls, including cancellation and restart. It writes a temporary deployment and tests rollback in a QA directory next to the supplied setup executable. It does not run the vendor packages, change the registry or create shortcuts. Test a real fresh install and uninstall on a separate Windows 11 ARM64 machine before public distribution.

## Third-party packages

- [Microsoft runtime deployment and redistribution terms](https://learn.microsoft.com/en-us/cpp/windows/redistributing-visual-cpp-files?view=msvc-170)
- [Windows Packet Filter ARM64](https://github.com/wiresock/ndisapi/releases/tag/v3.6.2)
- [ProxiFyre 2.11.0](https://github.com/wiresock/proxifyre/releases/tag/v2.11.0)

See ARM64.txt for usage, limitations and attribution. The ProxiFyre console engine source archive and the NLog configuration are included in third_party. The installer does not register a ProxiFyre service. Windows will prompt for elevation only for missing shared components when run as a standard user. Existing FlClash profiles stay in their regular user folders.
