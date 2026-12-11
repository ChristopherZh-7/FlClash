[Setup]
AppId={{APP_ID}}
AppVersion={{APP_VERSION}}
AppName={{DISPLAY_NAME}}
AppPublisher={{PUBLISHER_NAME}}
AppPublisherURL={{PUBLISHER_URL}}
AppSupportURL={{PUBLISHER_URL}}
AppUpdatesURL={{PUBLISHER_URL}}
DefaultDirName={{INSTALL_DIR_NAME}}
DisableProgramGroupPage=yes
OutputDir=.
OutputBaseFilename={{OUTPUT_BASE_FILENAME}}
Compression=lzma
SolidCompression=yes
SetupIconFile={{SETUP_ICON_FILE}}
WizardStyle=modern
PrivilegesRequired=admin
ArchitecturesAllowed={{ARCH}}
ArchitecturesInstallIn64BitMode={{ARCH}}

[Code]
const
  SYNCHRONIZE = $00100000;

var
  ProcServiceWasRunning: Boolean;

function OpenProcess(dwDesiredAccess: DWORD; bInheritHandle: BOOL; dwProcessId: DWORD): THandle;
  external 'OpenProcess@kernel32.dll stdcall';
function WaitForSingleObject(hHandle: THandle; dwMilliseconds: DWORD): DWORD;
  external 'WaitForSingleObject@kernel32.dll stdcall';
function CloseHandle(hObject: THandle): BOOL;
  external 'CloseHandle@kernel32.dll stdcall';

// The app passes /updatefrom=<pid> (windowsUpdateArguments in lib/common)
// and exits on its own, stopping the Core and clearing the system proxy.
function UpdatingAppPid: Integer;
begin
  Result := StrToIntDef(ExpandConstant('{param:updatefrom|0}'), 0);
end;

function IsAppUpdate: Boolean;
begin
  Result := UpdatingAppPid > 0;
end;

procedure WaitForUpdatingApp;
var
  Handle: THandle;
begin
  if not IsAppUpdate then
    Exit;
  Handle := OpenProcess(SYNCHRONIZE, False, UpdatingAppPid);
  if Handle <> 0 then
  begin
    WaitForSingleObject(Handle, 15000);
    CloseHandle(Handle);
  end;
end;

// FlClash and FlClash rs ship processes of the same names, so a name alone
// would also end the other installation's.
procedure KillProcesses;
var
  AppDir: String;
  ResultCode: Integer;
begin
  AppDir := AddBackslash(ExpandConstant('{app}'));
  StringChangeEx(AppDir, '''', '''''', True);
  Exec('powershell.exe',
    '-NoProfile -NonInteractive -Command "Get-Process -Name FlClash,FlClashCore,FlClashHelperService,flclash-procsvc -ErrorAction SilentlyContinue | ' +
    'Where-Object { $_.Path -and $_.Path.StartsWith(''' + AppDir + ''', [StringComparison]::OrdinalIgnoreCase) } | Stop-Process -Force"',
    '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
end;

procedure UnregisterHelperService;
var
  ResultCode: Integer;
begin
  // Use sc.exe directly instead of running the previously installed
  // FlClashHelperService.exe: older builds without the windows-service feature
  // ignore `uninstall` and stay alive listening on 127.0.0.1:47890.
  Exec(ExpandConstant('{sys}\sc.exe'), 'stop FlClashHelperService', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Exec(ExpandConstant('{sys}\sc.exe'), 'delete FlClashHelperService', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
end;

function IsArm64Host: Boolean;
begin
  Result := ProcessorArchitecture = paARM64;
end;

procedure CleanupProcServiceOnArm64;
var
  ProcSvcPath: String;
  ResultCode: Integer;
begin
  // WinDivert64.sys cannot load on Windows ARM64 kernels; force-clean any
  // previously installed or wedged FlClashProcSvc and residual WFP filters.
  Exec(ExpandConstant('{sys}\sc.exe'), 'stop FlClashProcSvc', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /IM flclash-procsvc.exe', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Exec(ExpandConstant('{sys}\sc.exe'), 'delete FlClashProcSvc', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  ProcSvcPath := ExpandConstant('{app}\flclash-procsvc.exe');
  if not FileExists(ProcSvcPath) then
    ProcSvcPath := ExpandConstant('{commonpf64}\FlClash\ProcessRouting\flclash-procsvc.exe');
  if FileExists(ProcSvcPath) then
    Exec(ProcSvcPath, '--cleanup', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  DelTree(ExpandConstant('{commonpf64}\FlClash\ProcessRouting'), True, True, True);
  DelTree(ExpandConstant('{app}\procsvc'), True, True, True);
end;

procedure StopProcService;
var
  ResultCode: Integer;
begin
  if IsArm64Host then
  begin
    ProcServiceWasRunning := False;
    CleanupProcServiceOnArm64;
    Exit;
  end;
  ProcServiceWasRunning :=
    Exec(ExpandConstant('{sys}\sc.exe'), 'stop FlClashProcSvc', '', SW_HIDE, ewWaitUntilTerminated, ResultCode) and
    (ResultCode = 0);
end;

procedure SyncProcServiceBinariesIfInstalled;
var
  DstDir, SrcSvc, DstSvc, SrcDll, DstDll: String;
  Attempt: Integer;
begin
  if IsArm64Host then
    Exit;
  DstDir := ExpandConstant('{commonpf64}\FlClash\ProcessRouting');
  DstSvc := DstDir + '\flclash-procsvc.exe';
  if (not DirExists(DstDir)) or (not FileExists(DstSvc)) then
    Exit;
  SrcSvc := ExpandConstant('{app}\flclash-procsvc.exe');
  SrcDll := ExpandConstant('{app}\procsvc\ProxyBridgeCore.dll');
  DstDll := DstDir + '\ProxyBridgeCore.dll';
  for Attempt := 1 to 6 do
  begin
    if (not FileExists(SrcSvc) or FileCopy(SrcSvc, DstSvc, False)) and
       (not FileExists(SrcDll) or FileCopy(SrcDll, DstDll, False)) then
      Exit;
    Sleep(500);
  end;
end;

procedure StartProcServiceIfNeeded;
var
  ResultCode: Integer;
begin
  if (not IsArm64Host) and ProcServiceWasRunning then
  begin
    Exec(ExpandConstant('{sys}\sc.exe'), 'start FlClashProcSvc', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  end;
end;

procedure UnregisterProcService;
var
  ProcSvcPath: String;
  ResultCode: Integer;
begin
  ProcSvcPath := ExpandConstant('{app}\\flclash-procsvc.exe');
  if FileExists(ProcSvcPath) then
  begin
    if (not Exec(ProcSvcPath, '--uninstall', '', SW_HIDE, ewWaitUntilTerminated, ResultCode)) or (ResultCode <> 0) then
    begin
      Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /IM flclash-procsvc.exe', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
      Exec(ExpandConstant('{sys}\sc.exe'), 'delete FlClashProcSvc', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
    end;
  end else
  begin
    Exec(ExpandConstant('{sys}\sc.exe'), 'stop FlClashProcSvc', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
    Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /IM flclash-procsvc.exe', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
    Exec(ExpandConstant('{sys}\sc.exe'), 'delete FlClashProcSvc', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  end;
end;

procedure ClearStaleProxy;
var
  AppPath: String;
  ResultCode: Integer;
begin
  AppPath := ExpandConstant('{app}\\{{EXECUTABLE_NAME}}');
  if FileExists(AppPath) then
  begin
    Exec(AppPath, '--clear-stale-proxy', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  end;
end;

function PointsIntoApp(Value: String): Boolean;
begin
  Result := Pos(Lowercase(AddBackslash(ExpandConstant('{app}'))), Lowercase(Value)) > 0;
end;

// The value name is appName, which DISPLAY_NAME follows, and the schemes are
// protocolSchemes, both in lib/common.
procedure RemoveUserRegistrations;
var
  Schemes: TArrayOfString;
  Value: String;
  i: Integer;
begin
  if RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', '{{DISPLAY_NAME}}', Value) and PointsIntoApp(Value) then
  begin
    RegDeleteValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', '{{DISPLAY_NAME}}');
    RegDeleteValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run', '{{DISPLAY_NAME}}');
  end;

  Schemes := ['clash', 'clashmeta', 'flclash'];
  for i := 0 to GetArrayLength(Schemes)-1 do
  begin
    if RegQueryStringValue(HKCU, 'Software\Classes\' + Schemes[i] + '\shell\open\command', '', Value) and PointsIntoApp(Value) then
    begin
      RegDeleteKeyIncludingSubkeys(HKCU, 'Software\Classes\' + Schemes[i]);
    end;
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  WaitForUpdatingApp;
  StopProcService;
  UnregisterHelperService;
  Sleep(500);
  KillProcesses;
  Result := '';
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
  begin
    ClearStaleProxy;
    SyncProcServiceBinariesIfInstalled;
    StartProcServiceIfNeeded;
  end;
end;

function InitializeUninstall(): Boolean;
begin
  UnregisterProcService;
  UnregisterHelperService;
  KillProcesses;
  ClearStaleProxy;
  Result := True;
end;

// path_provider names these folders after CompanyName and ProductName in
// windows/runner/Runner.rc.
procedure RemoveUserData;
begin
  DelTree(ExpandConstant('{userappdata}\com.follow\clash'), True, True, True);
  DelTree(ExpandConstant('{localappdata}\com.follow\clash'), True, True, True);
  RemoveDir(ExpandConstant('{userappdata}\com.follow'));
  RemoveDir(ExpandConstant('{localappdata}\com.follow'));
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usPostUninstall then
  begin
    RemoveUserRegistrations;
    if not UninstallSilent and (MsgBox(CustomMessage('RemoveUserData'), mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES) then
    begin
      RemoveUserData;
    end;
  end;
end;

[Languages]
Name: "chineseSimplified"; MessagesFile: "{{CHINESE_SIMPLIFIED_MESSAGES}}"
Name: "english"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
english.RemoveUserData=Also delete your profiles and settings?

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
[Files]
Source: "{{SOURCE_DIR}}\\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
; NOTE: Don't use "Flags: ignoreversion" on any shared system files

[Icons]
Name: "{autoprograms}\\{{DISPLAY_NAME}}"; Filename: "{app}\\{{EXECUTABLE_NAME}}"
Name: "{autodesktop}\\{{DISPLAY_NAME}}"; Filename: "{app}\\{{EXECUTABLE_NAME}}"; Tasks: desktopicon
[Run]
Filename: "{app}\\{{EXECUTABLE_NAME}}"; Description: "{cm:LaunchProgram,{{DISPLAY_NAME}}}"; Flags: runascurrentuser nowait postinstall skipifsilent
Filename: "{app}\\{{EXECUTABLE_NAME}}"; Flags: runascurrentuser nowait; Check: IsAppUpdate
