# Builds third_party/proxybridge/src into libclash/windows/procsvc/ProxyBridgeCore.dll
# using MSVC when available, falling back to llvm-mingw clang.
# Run `node tool/procsvc/fetch-windivert.mjs` first.
$ErrorActionPreference = 'Stop'

$Root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$WinDivertPath = Join-Path $Root 'third_party\windivert\WinDivert-2.2.2-A'
$SourcePath = Join-Path $Root 'third_party\proxybridge\src'
$OutDir = Join-Path $Root 'libclash\windows\procsvc'
$OutputDLL = Join-Path $OutDir 'ProxyBridgeCore.dll'
$Arch = 'x64'

$SourceNames = 'ProxyBridge.c pb_util.c pb_process.c pb_rules.c pb_proxy.c pb_dns.c pb_socks5.c pb_http.c pb_conntrack.c pb_udp.c pb_relay.c pb_sockmap.c'.Split(' ')

if (-not (Test-Path (Join-Path $WinDivertPath 'include\windivert.h'))) {
    Write-Error "WinDivert not found at: $WinDivertPath (run: node tool/procsvc/fetch-windivert.mjs)"
    exit 1
}

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

$ObjDir = Join-Path ([System.IO.Path]::GetTempPath()) ("proxybridge-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $ObjDir | Out-Null
$ResFile = Join-Path $ObjDir 'core.res'

try {
    $vsWhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
    $vsPath = if (Test-Path $vsWhere) {
        & $vsWhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    } else {
        $null
    }
    $vcvars = if ($vsPath) { Join-Path $vsPath 'VC\Auxiliary\Build\vcvarsall.bat' } else { $null }

    if ($vcvars -and (Test-Path $vcvars)) {
        $sources = ($SourceNames | ForEach-Object { "`"$(Join-Path $SourcePath $_)`"" }) -join ' '
        $clArgs = '/nologo /O2 /Ot /GL /Gy /W4 /wd4100 /wd4189 /wd4267 /wd4244 /wd4996 ' +
                  '/D_CRT_SECURE_NO_WARNINGS /D_WINSOCK_DEPRECATED_NO_WARNINGS /DPROXYBRIDGE_EXPORTS /DNDEBUG ' +
                  '/arch:SSE2 /fp:fast /GS /guard:cf /Qpar ' +
                  "/Fo`"$ObjDir/`" " +
                  "/I`"$WinDivertPath\include`" " +
                  "$sources " +
                  "`"$ResFile`" " +
                  '/LD ' +
                  '/link /LTCG /OPT:REF /OPT:ICF /RELEASE /DYNAMICBASE /NXCOMPAT ' +
                  "/LIBPATH:`"$WinDivertPath\$Arch`" " +
                  'WinDivert.lib ws2_32.lib iphlpapi.lib ' +
                  "/OUT:`"$OutputDLL`" /IMPLIB:`"$ObjDir\ProxyBridgeCore.lib`""

        $batFile = Join-Path $ObjDir 'build.cmd'
        $batLines = @(
            '@echo off',
            "set `"PATH=$(Split-Path $vsWhere);%PATH%`"",
            "call `"$vcvars`" $Arch >nul || exit /b 1",
            "rc /nologo /fo `"$ResFile`" `"$(Join-Path $SourcePath 'core.rc')`" || exit /b 1",
            "cl.exe $clArgs"
        )
        Set-Content -Path $batFile -Value $batLines -Encoding ASCII
        Write-Host "Compiling ProxyBridgeCore.dll with MSVC ($vsPath)"
        $ErrorActionPreference = 'Continue'
        cmd /c "`"$batFile`"" 2>&1 | ForEach-Object { Write-Host $_ }
        $buildExit = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        if ($buildExit -ne 0) { Write-Error "MSVC build failed (exit $buildExit)"; exit 1 }
    } else {
        $clang = Get-Command 'x86_64-w64-mingw32-clang.exe' -ErrorAction SilentlyContinue
        if (-not $clang) { $clang = Get-Command 'clang.exe' -ErrorAction SilentlyContinue }
        if (-not $clang) {
            Write-Error 'Neither Visual Studio C++ tools nor llvm-mingw clang found on PATH'
            exit 1
        }
        Write-Host "Compiling ProxyBridgeCore.dll with clang ($($clang.Source))"
        $srcList = $SourceNames | ForEach-Object { Join-Path $SourcePath $_ }
        $argsList = @(
            '-shared', '-O2', '-DPROXYBRIDGE_EXPORTS', '-DNDEBUG',
            '-D_CRT_SECURE_NO_WARNINGS', '-D_WINSOCK_DEPRECATED_NO_WARNINGS',
            '-I', (Join-Path $WinDivertPath 'include')
        ) + $srcList + @(
            '-L', (Join-Path $WinDivertPath $Arch),
            '-lWinDivert', '-lws2_32', '-liphlpapi',
            '-o', $OutputDLL
        )
        & $clang.Source @argsList
        if ($LASTEXITCODE -ne 0) { Write-Error "clang build failed (exit $LASTEXITCODE)"; exit 1 }
    }

    if (-not (Test-Path $OutputDLL)) { Write-Error "Output not produced: $OutputDLL"; exit 1 }
    Write-Host "Built: $OutputDLL"
} finally {
    Remove-Item $ObjDir -Recurse -Force -ErrorAction SilentlyContinue
}
