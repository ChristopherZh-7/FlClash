# Run with PowerShell 7 on Windows 11 ARM64 using a clean portable archive.
[CmdletBinding()]
param(
 [Parameter(Mandatory)] [string] $PortableZip,
 [Parameter(Mandatory)] [string] $AppSo,
 [Parameter(Mandatory)] [string] $CoreExe,
 [Parameter(Mandatory)] [string] $RouterDll,
 [Parameter(Mandatory)] [string] $Destination
)
$ErrorActionPreference='Stop'
$archive=(Resolve-Path -LiteralPath $PortableZip).Path
$aot=(Resolve-Path -LiteralPath $AppSo).Path
$core=(Resolve-Path -LiteralPath $CoreExe).Path
$router=(Resolve-Path -LiteralPath $RouterDll).Path
$output=(Resolve-Path -LiteralPath $Destination).Path
$build=Join-Path $PSScriptRoot ("build-"+[Guid]::NewGuid().ToString("N").Substring(0,8))
$null=New-Item -ItemType Directory -Path $build
$cc="$env:windir\Microsoft.NET\FrameworkArm64\v4.0.30319\csc.exe"
$prefix='FlClash-Apps-ARM64'
$root=Join-Path $build $prefix
[IO.Compression.ZipFile]::ExtractToDirectory($archive,$build)
if(!(Test-Path "$root/FlClash.exe") -or (Test-Path "$root/AppRouter/app-config.json")){throw 'Use a clean portable ZIP'}
$items=@(Get-ChildItem $root -Recurse -File -Force)
if($items.Count -ne 64 -or ($items | Where-Object Name -Match 'preferences|^config\.|^app-config\.|\.db$|\.sqlite$|\.log$|\.yaml$')){throw 'Unexpected package contents'}
$bytes=[IO.File]::ReadAllBytes($aot)
if([BitConverter]::ToUInt16($bytes,18) -ne 183 -or !([Text.Encoding]::ASCII.GetString($bytes).Contains('ProxiFyre.exe'))){throw 'Incorrect app.so'}
Copy-Item -LiteralPath $aot -Destination "$root/data/app.so" -Force
if ([Reflection.AssemblyName]::GetAssemblyName($router).FullName -ne 'socksify, Version=2.11.0.0, Culture=neutral, PublicKeyToken=null'){throw 'Incorrect router assembly'}
foreach ($binary in $router,$core) {
$pe=[IO.BinaryReader]::new([IO.File]::OpenRead($binary))
try {
 if($pe.ReadUInt16() -ne 0x5a4d){throw 'Missing MZ header'}
 $pe.BaseStream.Position=0x3c
 $pos=$pe.ReadInt32()
 $pe.BaseStream.Position=$pos
 if($pe.ReadUInt32() -ne 0x4550 -or $pe.ReadUInt16() -ne 0xaa64){throw 'Both native binaries must be Windows ARM64'}
}finally{$pe.Dispose()}
}
Copy-Item -LiteralPath $router -Destination "$root/AppRouter/socksify.dll" -Force
if((Get-FileHash "$root/AppRouter/socksify.dll").Hash -ne (Get-FileHash $router).Hash){throw 'Unexpected router payload'}
Copy-Item -LiteralPath $core -Destination "$root/FlClashCore.exe" -Force
if((Get-FileHash "$root/FlClashCore.exe").Hash -ne (Get-FileHash $core).Hash){throw 'Unexpected core payload'}
Get-Content "$PSScriptRoot/Readme.txt" -Raw | Set-Content "$root/使用说明.txt" -Encoding utf8BOM
$expected=@{
 'VC_redist.arm64.exe'='5139E1440C3A20B92153A4DB561C069A0175AAF76C276C3E5B6F56099EDCF4B0'
 'Windows.Packet.Filter.3.6.2.1.ARM64.msi'='B13C6832C9E5C0C14948BBF5C17CCBE65DFF55C0F6069DF01494D97EBD1F3D69'
}
foreach($k in $expected.Keys){
 $file=Join-Path "$root/Setup" $k
 if ((Get-FileHash $file).Hash -ne $expected[$k] -or (Get-AuthenticodeSignature $file).Status -ne 'Valid'){throw "Prerequisite verification failed $k"}
}
$icon="$root\data\flutter_assets\assets\images\icon.ico"
$common=@('/nologo','/target:winexe','/platform:anycpu','/optimize+','/codepage:65001','/r:Microsoft.CSharp.dll',"/win32manifest:$PSScriptRoot\setup.manifest","/win32icon:$icon")
$names=@($items|ForEach-Object {[IO.Path]::GetRelativePath($root,$_.FullName)}|Sort-Object)
$names | Where-Object { !$_.StartsWith('Setup\') } | Set-Content "$build\files.txt" -Encoding utf8
$portablePath=Join-Path $build "$prefix-v5.zip"
[IO.Compression.ZipFile]::CreateFromDirectory($root,$portablePath,[IO.Compression.CompressionLevel]::Fastest,$true)
& $cc @common "/out:$root\Uninstall.exe" "/resource:$build\files.txt,Files" "$PSScriptRoot\Shared.cs" "$PSScriptRoot\Remove.cs"
if($LASTEXITCODE -ne 0){throw 'Uninstaller compilation failed'}
@($names+'Uninstall.exe') | ForEach-Object { (Get-FileHash -LiteralPath (Join-Path $root $_)).Hash+' '+$_ } | Set-Content "$build\hashes.txt" -Encoding utf8
[IO.Compression.ZipFile]::CreateFromDirectory($root,"$build\bundle.zip",[IO.Compression.CompressionLevel]::Fastest,$false)
$fileName="$prefix-v5-Setup.exe"
& $cc @common "/out:$build\$fileName" "/resource:$build\bundle.zip,Bundle" "/resource:$build\hashes.txt,Hashes" /r:System.IO.Compression.dll /r:System.ServiceProcess.dll "$PSScriptRoot\Shared.cs" "$PSScriptRoot\Setup.cs" "$PSScriptRoot\Bundle.cs"
if($LASTEXITCODE -ne 0){throw 'Setup compilation failed'}
Copy-Item -LiteralPath "$build\$fileName" -Destination $output -Force
Copy-Item -LiteralPath $portablePath -Destination $output -Force
"Build folder: $build"
Get-FileHash (Join-Path $output $fileName),(Join-Path $output "$prefix-v5.zip") | Format-Table Hash,Path
