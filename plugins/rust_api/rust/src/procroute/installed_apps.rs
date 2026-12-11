use serde::{Deserialize, Serialize};
use std::collections::{HashMap, HashSet};
use std::path::{Path, PathBuf};

#[derive(Serialize, Clone, Debug, PartialEq, Eq)]
#[serde(rename_all = "camelCase")]
pub struct InstalledAppInfo {
    pub id: String,
    pub name: String,
    pub source: String,
    pub target_kind: String,
    pub target_value: String,
    pub install_dir: Option<String>,
    pub processes: Vec<String>,
    pub running: bool,
    pub local_icon: Option<String>,
}

#[derive(Deserialize, Clone, Debug)]
#[serde(rename_all = "camelCase")]
pub struct IconExtractTarget {
    pub key: String,
    pub target_kind: String,
    pub target_value: String,
}

const SELF_PROCESS_NAMES: [&str; 4] = [
    "flclash.exe",
    "flclashcore.exe",
    "flclashhelperservice.exe",
    "flclash-procsvc.exe",
];

fn is_self_process(exe_name: &str) -> bool {
    let lower = exe_name.to_ascii_lowercase();
    SELF_PROCESS_NAMES.iter().any(|&p| p == lower)
}

fn is_noise_executable(exe_name: &str) -> bool {
    let lower = exe_name.to_ascii_lowercase();
    if !lower.ends_with(".exe") || lower.len() <= 4 {
        return true;
    }
    if is_self_process(&lower) {
        return true;
    }
    const EXACT: [&str; 36] = [
        "uninstall.exe",
        "uninst.exe",
        "unins000.exe",
        "unins001.exe",
        "setup.exe",
        "installer.exe",
        "update.exe",
        "updater.exe",
        "squirrel.exe",
        "elevate.exe",
        "elevation_service.exe",
        "elevated_tracing_service.exe",
        "createdump.exe",
        "crashpad_handler.exe",
        "crashreporter.exe",
        "notification_helper.exe",
        "openconsole.exe",
        "conhost.exe",
        "chrmstp.exe",
        "chrome_proxy.exe",
        "chrome_pwa_launcher.exe",
        "dictation-ducking.exe",
        "nacl64.exe",
        "dxsetup.exe",
        "repair.exe",
        "stub.exe",
        "msiexec.exe",
        "rundll32.exe",
        "regsvr32.exe",
        "cmd.exe",
        "powershell.exe",
        "explorer.exe",
        "rg.exe",
        "restartagent.exe",
        "appvcleaner.exe",
        "logcollector.exe",
    ];
    if EXACT.iter().any(|&x| x == lower) {
        return true;
    }
    lower.starts_with("unins")
        || lower.contains("uninstall")
        || lower.starts_with("vcredist")
        || lower.starts_with("crashpad")
        || lower.ends_with("-setup.exe")
        || lower.ends_with("_setup.exe")
        || lower.ends_with("_updater.exe")
        || lower.ends_with("-updater.exe")
        || lower.ends_with("installer.exe")
}

fn is_noise_shortcut_name(name: &str) -> bool {
    let lower = name.trim().to_ascii_lowercase();
    if lower.is_empty() {
        return true;
    }
    lower.starts_with("uninstall")
        || lower.contains("卸载")
        || lower.contains("readme")
        || lower.contains("license")
        || lower.contains("documentation")
        || lower.contains("manual")
        || lower.contains("help")
        || lower.contains("website")
        || lower.contains("release notes")
        || lower.contains("developer command prompt")
        || lower.contains("developer powershell")
}

fn is_system_or_shared_dir(dir: &Path) -> bool {
    let norm = dir
        .to_string_lossy()
        .replace('/', "\\")
        .trim_end_matches('\\')
        .to_ascii_lowercase();
    if norm.len() <= 3 {
        return true;
    }
    let blocked_exact: Vec<String> = [
        std::env::var("SystemRoot").ok(),
        std::env::var("SystemRoot")
            .ok()
            .map(|r| format!(r"{r}\System32")),
        std::env::var("SystemRoot")
            .ok()
            .map(|r| format!(r"{r}\SysWOW64")),
        std::env::var("ProgramFiles").ok(),
        std::env::var("ProgramFiles(x86)").ok(),
        std::env::var("ProgramData").ok(),
        std::env::var("LOCALAPPDATA").ok(),
        std::env::var("LOCALAPPDATA")
            .ok()
            .map(|r| format!(r"{r}\Programs")),
        std::env::var("APPDATA").ok(),
        std::env::var("USERPROFILE").ok(),
        std::env::var("USERPROFILE")
            .ok()
            .map(|r| format!(r"{r}\Desktop")),
        std::env::var("USERPROFILE")
            .ok()
            .map(|r| format!(r"{r}\Downloads")),
        std::env::var("USERPROFILE")
            .ok()
            .map(|r| format!(r"{r}\Documents")),
        std::env::var("TEMP").ok(),
    ]
    .into_iter()
    .flatten()
    .map(|p| {
        p.replace('/', "\\")
            .trim_end_matches('\\')
            .to_ascii_lowercase()
    })
    .collect();

    if blocked_exact.iter().any(|b| b == &norm) {
        return true;
    }
    if norm.ends_with(r"\windowsapps") || norm.ends_with(r"\bin") {
        return true;
    }
    if let Ok(sys_root) = std::env::var("SystemRoot") {
        let sys_lower = sys_root
            .replace('/', "\\")
            .trim_end_matches('\\')
            .to_ascii_lowercase();
        if norm == sys_lower || norm.starts_with(&format!(r"{sys_lower}\")) {
            return true;
        }
    }
    false
}

/// Discovers companion `.exe` names inside a dedicated application directory
/// (depth <= 3, bounded entries) while skipping uninstallers/updaters/noise.
pub fn discover_companion_exes(main_exe: Option<&Path>, install_dir: Option<&Path>) -> Vec<String> {
    let mut out = Vec::new();
    let mut seen = HashSet::new();

    if let Some(main) = main_exe {
        if let Some(name) = main.file_name().and_then(|n| n.to_str()) {
            let trimmed = name.trim();
            if trimmed.to_ascii_lowercase().ends_with(".exe")
                && !is_self_process(trimmed)
                && seen.insert(trimmed.to_ascii_lowercase())
            {
                out.push(trimmed.to_string());
            }
        }
    }

    let Some(root) = install_dir else {
        return out;
    };
    if !root.is_dir() || is_system_or_shared_dir(root) {
        return out;
    }

    let mut visited_entries = 0usize;
    let mut stack: Vec<(PathBuf, usize)> = vec![(root.to_path_buf(), 0)];
    let mut companions = Vec::new();

    while let Some((dir, depth)) = stack.pop() {
        let Ok(rd) = std::fs::read_dir(&dir) else {
            continue;
        };
        for entry in rd.flatten() {
            visited_entries += 1;
            if visited_entries > 450 {
                break;
            }
            let path = entry.path();
            let Ok(ft) = entry.file_type() else {
                continue;
            };
            if ft.is_dir() {
                if depth < 3 {
                    let dir_name = entry.file_name().to_string_lossy().to_ascii_lowercase();
                    if !matches!(
                        dir_name.as_str(),
                        "node_modules"
                            | ".git"
                            | "locales"
                            | "cache"
                            | "gpucache"
                            | "code cache"
                            | "crashpad"
                            | "logs"
                            | "temp"
                            | "tmp"
                    ) {
                        stack.push((path, depth + 1));
                    }
                }
            } else if ft.is_file() {
                let name = entry.file_name().to_string_lossy().into_owned();
                if !is_noise_executable(&name) && seen.insert(name.to_ascii_lowercase()) {
                    companions.push(name);
                }
            }
        }
        if visited_entries > 450 || out.len() + companions.len() >= 12 {
            break;
        }
    }

    companions.sort_by_key(|s| s.to_ascii_lowercase());
    companions.truncate(12usize.saturating_sub(out.len()));
    out.extend(companions);
    out
}

fn clean_display_name(raw: &str, fallback_exe: Option<&Path>) -> String {
    let trimmed = raw.trim();
    if !trimmed.is_empty() {
        return trimmed.to_string();
    }
    fallback_exe
        .and_then(|p| p.file_stem())
        .map(|s| s.to_string_lossy().into_owned())
        .unwrap_or_default()
}

fn infer_install_dir(exe_path: &Path) -> Option<PathBuf> {
    let parent = exe_path.parent()?;
    if is_system_or_shared_dir(parent) {
        return None;
    }
    // Many apps place binaries under `<AppRoot>\bin\foo.exe` or `<AppRoot>\app-1.2.3\foo.exe`.
    let parent_name = parent
        .file_name()
        .map(|n| n.to_string_lossy().to_ascii_lowercase())
        .unwrap_or_default();
    if (parent_name == "bin" || parent_name.starts_with("app-"))
        && parent
            .parent()
            .is_some_and(|gp| !is_system_or_shared_dir(gp))
    {
        return parent.parent().map(Path::to_path_buf);
    }
    Some(parent.to_path_buf())
}

#[cfg(windows)]
fn resolve_squirrel_target(update_exe: &Path, args: &str) -> Option<PathBuf> {
    let parent = update_exe.parent()?;
    // Parse `--processStart Foo.exe` or `--processStart "Foo.exe"`
    let lower_args = args.to_ascii_lowercase();
    let idx = lower_args.find("--processstart")?;
    let after = args[idx + "--processstart".len()..].trim_start();
    let after = after.strip_prefix('=').unwrap_or(after).trim_start();
    let exe_name = if let Some(rest) = after.strip_prefix('"') {
        rest.split('"').next().unwrap_or("")
    } else {
        after.split_whitespace().next().unwrap_or("")
    };
    if exe_name.is_empty() || !exe_name.to_ascii_lowercase().ends_with(".exe") {
        return None;
    }
    // Check direct sibling first, then newest `app-*` subdirectory.
    let direct = parent.join(exe_name);
    if direct.is_file() {
        return Some(direct);
    }
    let mut app_dirs: Vec<PathBuf> = std::fs::read_dir(parent)
        .ok()?
        .flatten()
        .map(|e| e.path())
        .filter(|p| {
            p.is_dir()
                && p.file_name()
                    .and_then(|n| n.to_str())
                    .is_some_and(|n| n.to_ascii_lowercase().starts_with("app-"))
        })
        .collect();
    app_dirs.sort();
    app_dirs.reverse();
    for dir in app_dirs {
        let candidate = dir.join(exe_name);
        if candidate.is_file() {
            return Some(candidate);
        }
    }
    None
}

#[cfg(windows)]
fn resolve_lnk(lnk_path: &Path) -> Option<(PathBuf, String)> {
    use windows::core::{Interface, HSTRING};
    use windows::Win32::System::Com::{
        CoCreateInstance, IPersistFile, CLSCTX_INPROC_SERVER, STGM_READ,
    };
    use windows::Win32::UI::Shell::{IShellLinkW, ShellLink};

    unsafe {
        let link: IShellLinkW = CoCreateInstance(&ShellLink, None, CLSCTX_INPROC_SERVER).ok()?;
        let persist: IPersistFile = link.cast().ok()?;
        persist
            .Load(&HSTRING::from(lnk_path.as_os_str()), STGM_READ)
            .ok()?;

        let mut path_buf = [0u16; 1024];
        link.GetPath(&mut path_buf, std::ptr::null_mut(), 0).ok()?;
        let path_end = path_buf
            .iter()
            .position(|&c| c == 0)
            .unwrap_or(path_buf.len());
        let raw_path = String::from_utf16_lossy(&path_buf[..path_end])
            .trim()
            .to_string();
        if raw_path.is_empty() {
            return None;
        }

        let mut args_buf = [0u16; 1024];
        let _ = link.GetArguments(&mut args_buf);
        let args_end = args_buf
            .iter()
            .position(|&c| c == 0)
            .unwrap_or(args_buf.len());
        let args = String::from_utf16_lossy(&args_buf[..args_end])
            .trim()
            .to_string();

        Some((PathBuf::from(raw_path), args))
    }
}

#[cfg(windows)]
fn scan_start_menu_apps(running_names: &HashSet<String>) -> Vec<InstalledAppInfo> {
    use windows::Win32::System::Com::{CoInitializeEx, CoUninitialize, COINIT_APARTMENTTHREADED};

    let mut roots = Vec::new();
    if let Ok(pd) = std::env::var("ProgramData") {
        roots.push(PathBuf::from(pd).join(r"Microsoft\Windows\Start Menu\Programs"));
    }
    if let Ok(ad) = std::env::var("APPDATA") {
        roots.push(PathBuf::from(ad).join(r"Microsoft\Windows\Start Menu\Programs"));
    }

    let mut found = Vec::new();
    let com_ok = unsafe { CoInitializeEx(None, COINIT_APARTMENTTHREADED).is_ok() };

    for root in roots {
        if !root.is_dir() {
            continue;
        }
        let mut stack = vec![(root, 0usize)];
        while let Some((dir, depth)) = stack.pop() {
            let Ok(rd) = std::fs::read_dir(&dir) else {
                continue;
            };
            for entry in rd.flatten() {
                let path = entry.path();
                let Ok(ft) = entry.file_type() else {
                    continue;
                };
                if ft.is_dir() && depth < 4 {
                    stack.push((path, depth + 1));
                    continue;
                }
                if !ft.is_file() {
                    continue;
                }
                let is_lnk = path
                    .extension()
                    .and_then(|e| e.to_str())
                    .is_some_and(|e| e.eq_ignore_ascii_case("lnk"));
                if !is_lnk {
                    continue;
                }
                let shortcut_name = path
                    .file_stem()
                    .map(|s| s.to_string_lossy().into_owned())
                    .unwrap_or_default();
                if is_noise_shortcut_name(&shortcut_name) {
                    continue;
                }
                let Some((mut target_exe, args)) = resolve_lnk(&path) else {
                    continue;
                };
                if target_exe
                    .file_name()
                    .and_then(|n| n.to_str())
                    .is_some_and(|n| n.eq_ignore_ascii_case("update.exe"))
                {
                    if let Some(resolved) = resolve_squirrel_target(&target_exe, &args) {
                        target_exe = resolved;
                    }
                }
                if !target_exe.is_file() {
                    continue;
                }
                let exe_name = target_exe
                    .file_name()
                    .and_then(|n| n.to_str())
                    .unwrap_or("");
                if is_noise_executable(exe_name) {
                    continue;
                }
                if let Some(parent) = target_exe.parent() {
                    if let Ok(sys_root) = std::env::var("SystemRoot") {
                        let p_low = parent.to_string_lossy().to_ascii_lowercase();
                        let s_low = sys_root.to_ascii_lowercase();
                        if p_low == s_low || p_low.starts_with(&format!(r"{s_low}\")) {
                            continue;
                        }
                    }
                }

                let install_dir = infer_install_dir(&target_exe);
                let processes = discover_companion_exes(Some(&target_exe), install_dir.as_deref());
                if processes.is_empty() {
                    continue;
                }
                let running = processes
                    .iter()
                    .any(|p| running_names.contains(&p.to_ascii_lowercase()));
                let target_str = target_exe.to_string_lossy().into_owned();
                found.push(InstalledAppInfo {
                    id: format!("exe:{}", target_str.to_ascii_lowercase()),
                    name: clean_display_name(&shortcut_name, Some(&target_exe)),
                    source: "startMenu".to_string(),
                    target_kind: "exe".to_string(),
                    target_value: target_str,
                    install_dir: install_dir.map(|d| d.to_string_lossy().into_owned()),
                    processes,
                    running,
                    local_icon: None,
                });
            }
        }
    }

    if com_ok {
        unsafe { CoUninitialize() };
    }
    found
}

#[cfg(windows)]
fn is_noise_store_family(family: &str) -> bool {
    let f = family.to_ascii_lowercase();
    const SKIP_PREFIXES: [&str; 28] = [
        "microsoft.vclibs",
        "microsoft.ui.xaml",
        "microsoft.windowsappruntime",
        "microsoft.net.",
        "microsoft.directx",
        "microsoft.services.store",
        "microsoft.sechealthui",
        "microsoft.aad.",
        "microsoft.accounts",
        "microsoft.asynctextservice",
        "microsoft.bioenrollment",
        "microsoft.creddialoghost",
        "microsoft.ecapp",
        "microsoft.lockapp",
        "microsoft.win32webviewhost",
        "microsoft.windows.cloudexperiencehost",
        "microsoft.windows.shellexperiencehost",
        "microsoft.windows.startmenuexperiencehost",
        "microsoft.windows.search",
        "microsoft.windows.assignedaccess",
        "microsoft.windows.contentdeliverymanager",
        "microsoft.windows.oobe",
        "microsoft.windows.parentalcontrols",
        "microsoft.windows.peopleexperiencehost",
        "microsoft.windows.pinningconfirmationdialog",
        "microsoftwindows.client.",
        "windows.",
        "inputapp",
    ];
    SKIP_PREFIXES.iter().any(|&p| f.starts_with(p))
}

#[cfg(windows)]
fn scan_store_apps(running_names: &HashSet<String>) -> Vec<InstalledAppInfo> {
    use windows::core::HSTRING;
    use windows::Management::Deployment::PackageManager;

    let Ok(pm) = PackageManager::new() else {
        return Vec::new();
    };
    let Ok(packages) = pm.FindPackagesByUserSecurityId(&HSTRING::new()) else {
        return Vec::new();
    };

    let mut found = Vec::new();
    for pkg in packages {
        if pkg.IsFramework().unwrap_or(true) || pkg.IsResourcePackage().unwrap_or(true) {
            continue;
        }
        let Ok(id_obj) = pkg.Id() else {
            continue;
        };
        let family = id_obj
            .FamilyName()
            .map(|h| h.to_string_lossy())
            .unwrap_or_default();
        if family.is_empty() || is_noise_store_family(&family) {
            continue;
        }
        let Ok(entries) = pkg.GetAppListEntries() else {
            continue;
        };
        if entries.Size().unwrap_or(0) == 0 {
            continue;
        }
        let Ok(first_entry) = entries.GetAt(0) else {
            continue;
        };
        let display_name = first_entry
            .DisplayInfo()
            .and_then(|d| d.DisplayName())
            .map(|h| h.to_string_lossy())
            .unwrap_or_default();
        let trimmed_name = display_name.trim();
        if trimmed_name.is_empty() || trimmed_name.to_ascii_lowercase().starts_with("ms-resource:")
        {
            continue;
        }
        let aumid = first_entry
            .AppUserModelId()
            .map(|h| h.to_string_lossy())
            .unwrap_or_default();
        if aumid.is_empty() {
            continue;
        }
        let install_path = pkg
            .InstalledPath()
            .map(|h| h.to_string_lossy())
            .ok()
            .filter(|s| !s.is_empty())
            .map(PathBuf::from);
        let processes = discover_companion_exes(None, install_path.as_deref());
        if processes.is_empty() {
            continue;
        }
        let running = processes
            .iter()
            .any(|p| running_names.contains(&p.to_ascii_lowercase()));

        found.push(InstalledAppInfo {
            id: format!("store:{}", family.to_ascii_lowercase()),
            name: display_name.trim().to_string(),
            source: "store".to_string(),
            target_kind: "aumid".to_string(),
            target_value: aumid,
            install_dir: install_path.map(|p| p.to_string_lossy().into_owned()),
            processes,
            running,
            local_icon: None,
        });
    }
    found
}

#[cfg(windows)]
fn read_reg_string(hkey: windows_sys::Win32::System::Registry::HKEY, name: &str) -> Option<String> {
    use windows_sys::Win32::System::Registry::{RegQueryValueExW, REG_EXPAND_SZ, REG_SZ};

    let wide_name: Vec<u16> = name.encode_utf16().chain(Some(0)).collect();
    let mut ty = 0u32;
    let mut bytes_needed = 0u32;
    let status = unsafe {
        RegQueryValueExW(
            hkey,
            wide_name.as_ptr(),
            std::ptr::null(),
            &mut ty,
            std::ptr::null_mut(),
            &mut bytes_needed,
        )
    };
    if status != 0 || (ty != REG_SZ && ty != REG_EXPAND_SZ) || bytes_needed < 2 {
        return None;
    }
    let mut buf = vec![0u16; (bytes_needed as usize / 2) + 1];
    let mut len = (buf.len() * 2) as u32;
    let status = unsafe {
        RegQueryValueExW(
            hkey,
            wide_name.as_ptr(),
            std::ptr::null(),
            &mut ty,
            buf.as_mut_ptr() as *mut u8,
            &mut len,
        )
    };
    if status != 0 {
        return None;
    }
    let end = buf.iter().position(|&c| c == 0).unwrap_or(buf.len());
    let s = String::from_utf16_lossy(&buf[..end]).trim().to_string();
    (!s.is_empty()).then_some(s)
}

#[cfg(windows)]
fn read_reg_dword(hkey: windows_sys::Win32::System::Registry::HKEY, name: &str) -> Option<u32> {
    use windows_sys::Win32::System::Registry::{RegQueryValueExW, REG_DWORD};

    let wide_name: Vec<u16> = name.encode_utf16().chain(Some(0)).collect();
    let mut ty = 0u32;
    let mut val = 0u32;
    let mut len = std::mem::size_of::<u32>() as u32;
    let status = unsafe {
        RegQueryValueExW(
            hkey,
            wide_name.as_ptr(),
            std::ptr::null(),
            &mut ty,
            &mut val as *mut u32 as *mut u8,
            &mut len,
        )
    };
    (status == 0 && ty == REG_DWORD).then_some(val)
}

#[cfg(windows)]
fn parse_display_icon_exe(raw: &str) -> Option<PathBuf> {
    let trimmed = raw.trim();
    let without_idx = trimmed
        .rsplit_once(',')
        .map_or(trimmed, |(lhs, _)| lhs)
        .trim();
    let cleaned = without_idx.trim_matches('"').trim();
    let p = PathBuf::from(cleaned);
    (p.is_file()
        && p.extension()
            .and_then(|e| e.to_str())
            .is_some_and(|e| e.eq_ignore_ascii_case("exe")))
    .then_some(p)
}

#[cfg(windows)]
fn scan_uninstall_registry_apps(running_names: &HashSet<String>) -> Vec<InstalledAppInfo> {
    use windows_sys::Win32::System::Registry::{
        RegCloseKey, RegEnumKeyExW, RegOpenKeyExW, HKEY, HKEY_CURRENT_USER, HKEY_LOCAL_MACHINE,
        KEY_READ,
    };

    let roots: [(HKEY, &str); 3] = [
        (
            HKEY_CURRENT_USER,
            r"Software\Microsoft\Windows\CurrentVersion\Uninstall",
        ),
        (
            HKEY_LOCAL_MACHINE,
            r"SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall",
        ),
        (
            HKEY_LOCAL_MACHINE,
            r"SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall",
        ),
    ];

    let mut found = Vec::new();
    for (hive, subkey_str) in roots {
        let wide_sub: Vec<u16> = subkey_str.encode_utf16().chain(Some(0)).collect();
        let mut h_parent: HKEY = std::ptr::null_mut();
        if unsafe { RegOpenKeyExW(hive, wide_sub.as_ptr(), 0, KEY_READ, &mut h_parent) } != 0 {
            continue;
        }
        let mut idx = 0u32;
        let mut name_buf = [0u16; 256];
        loop {
            let mut name_len = name_buf.len() as u32;
            let st = unsafe {
                RegEnumKeyExW(
                    h_parent,
                    idx,
                    name_buf.as_mut_ptr(),
                    &mut name_len,
                    std::ptr::null_mut(),
                    std::ptr::null_mut(),
                    std::ptr::null_mut(),
                    std::ptr::null_mut(),
                )
            };
            if st != 0 {
                break;
            }
            idx += 1;
            let child_name: Vec<u16> = name_buf[..name_len as usize]
                .iter()
                .copied()
                .chain(Some(0))
                .collect();
            let mut h_child: HKEY = std::ptr::null_mut();
            if unsafe { RegOpenKeyExW(h_parent, child_name.as_ptr(), 0, KEY_READ, &mut h_child) }
                != 0
            {
                continue;
            }

            let sys_comp = read_reg_dword(h_child, "SystemComponent").unwrap_or(0);
            let display_name = read_reg_string(h_child, "DisplayName");
            let display_icon = read_reg_string(h_child, "DisplayIcon");
            let install_loc = read_reg_string(h_child, "InstallLocation");
            unsafe { RegCloseKey(h_child) };

            if sys_comp != 0 {
                continue;
            }
            let Some(name) = display_name else {
                continue;
            };
            let lower_name = name.to_ascii_lowercase();
            if is_noise_shortcut_name(&name)
                || lower_name.contains("redistributable")
                || lower_name.contains("runtime")
                || lower_name.contains("update for ")
                || lower_name.contains("security update")
                || lower_name.contains("driver")
                || lower_name.contains("sdk")
                || lower_name.contains("flclash")
            {
                continue;
            }

            let icon_exe = display_icon.as_deref().and_then(parse_display_icon_exe);
            let loc_dir = install_loc
                .as_deref()
                .map(|s| PathBuf::from(s.trim().trim_matches('"')))
                .filter(|p| p.is_dir() && !is_system_or_shared_dir(p));

            let main_exe = icon_exe.filter(|p| {
                p.file_name()
                    .and_then(|n| n.to_str())
                    .is_some_and(|n| !is_noise_executable(n))
            });
            let install_dir = loc_dir.or_else(|| main_exe.as_deref().and_then(infer_install_dir));
            let target_exe = match main_exe {
                Some(exe) => Some(exe),
                None => install_dir.as_deref().and_then(|dir| {
                    std::fs::read_dir(dir)
                        .ok()?
                        .flatten()
                        .map(|e| e.path())
                        .find(|p| {
                            p.is_file()
                                && p.file_name()
                                    .and_then(|n| n.to_str())
                                    .is_some_and(|n| !is_noise_executable(n))
                        })
                }),
            };
            let Some(target_exe) = target_exe else {
                continue;
            };
            let processes = discover_companion_exes(Some(&target_exe), install_dir.as_deref());
            if processes.is_empty() {
                continue;
            }
            let running = processes
                .iter()
                .any(|p| running_names.contains(&p.to_ascii_lowercase()));
            let target_str = target_exe.to_string_lossy().into_owned();
            found.push(InstalledAppInfo {
                id: format!("exe:{}", target_str.to_ascii_lowercase()),
                name: clean_display_name(&name, Some(&target_exe)),
                source: "registry".to_string(),
                target_kind: "exe".to_string(),
                target_value: target_str,
                install_dir: install_dir.map(|d| d.to_string_lossy().into_owned()),
                processes,
                running,
                local_icon: None,
            });
        }
        unsafe { RegCloseKey(h_parent) };
    }
    found
}

#[cfg(windows)]
pub fn scan_installed_apps() -> Vec<InstalledAppInfo> {
    let running_procs = super::processes::running_processes();
    let running_names: HashSet<String> = running_procs
        .iter()
        .map(|p| p.name.to_ascii_lowercase())
        .collect();

    // Priority order: Start Menu > Microsoft Store > Uninstall Registry > Running Apps
    let mut merged: Vec<InstalledAppInfo> = Vec::new();
    let mut seen_target: HashSet<String> = HashSet::new();
    let mut seen_name_dir: HashSet<String> = HashSet::new();
    let mut covered_proc_names: HashSet<String> = HashSet::new();
    let mut covered_install_dirs: Vec<String> = Vec::new();

    {
        let mut insert = |app: InstalledAppInfo| {
            let target_key = format!(
                "{}:{}",
                app.target_kind.to_ascii_lowercase(),
                app.target_value.to_ascii_lowercase()
            );
            if !seen_target.insert(target_key) {
                return;
            }
            let dir_key = app
                .install_dir
                .as_deref()
                .unwrap_or("")
                .trim_end_matches('\\')
                .to_ascii_lowercase();
            let name_dir_key = format!("{}::{}", app.name.to_ascii_lowercase(), dir_key);
            if !dir_key.is_empty() && !seen_name_dir.insert(name_dir_key) {
                return;
            }
            if !dir_key.is_empty() {
                covered_install_dirs.push(format!("{dir_key}\\"));
            }
            for p in &app.processes {
                covered_proc_names.insert(p.to_ascii_lowercase());
            }
            merged.push(app);
        };

        for app in scan_start_menu_apps(&running_names) {
            insert(app);
        }
        for app in scan_store_apps(&running_names) {
            insert(app);
        }
        for app in scan_uninstall_registry_apps(&running_names) {
            insert(app);
        }
    }

    // Add currently running user-space apps / portable binaries not yet covered
    // by any installed app or its install directory. Keep their own executable
    // focused so standalone CLI tools in shared toolchains do not pull unrelated
    // sibling utilities.
    let sys_root = std::env::var("SystemRoot")
        .unwrap_or_else(|_| r"C:\Windows".to_string())
        .to_ascii_lowercase();
    for proc in running_procs {
        if proc.exe_path.is_empty() || is_noise_executable(&proc.name) {
            continue;
        }
        let lower_path = proc.exe_path.to_ascii_lowercase();
        if lower_path.starts_with(&format!(r"{sys_root}\")) {
            continue;
        }
        if covered_proc_names.contains(&proc.name.to_ascii_lowercase())
            || covered_install_dirs
                .iter()
                .any(|dir_prefix| lower_path.starts_with(dir_prefix))
        {
            continue;
        }
        let target_key = format!("exe:{lower_path}");
        if !seen_target.insert(target_key) {
            continue;
        }
        let exe = PathBuf::from(&proc.exe_path);
        let install_dir = infer_install_dir(&exe);
        covered_proc_names.insert(proc.name.to_ascii_lowercase());
        merged.push(InstalledAppInfo {
            id: format!("exe:{lower_path}"),
            name: clean_display_name("", Some(&exe)),
            source: "running".to_string(),
            target_kind: "exe".to_string(),
            target_value: proc.exe_path,
            install_dir: install_dir.map(|d| d.to_string_lossy().into_owned()),
            processes: vec![proc.name],
            running: true,
            local_icon: None,
        });
    }

    // Sort: running apps first, then alphabetical by display name.
    merged.sort_by(|a, b| {
        b.running
            .cmp(&a.running)
            .then_with(|| a.name.to_ascii_lowercase().cmp(&b.name.to_ascii_lowercase()))
    });
    merged
}

#[cfg(not(windows))]
pub fn scan_installed_apps() -> Vec<InstalledAppInfo> {
    Vec::new()
}

#[cfg(windows)]
pub fn resolve_app_executables(exe_path: &str) -> Result<InstalledAppInfo, String> {
    let cleaned = exe_path.trim().trim_matches('"').replace('/', "\\");
    let path = PathBuf::from(&cleaned);
    if !path.is_file() {
        return Err(format!("Executable not found: {cleaned}"));
    }
    let exe_name = path
        .file_name()
        .and_then(|n| n.to_str())
        .ok_or_else(|| "Invalid executable name".to_string())?;
    if !exe_name.to_ascii_lowercase().ends_with(".exe") {
        return Err("Target file must be a .exe executable".to_string());
    }
    let install_dir = infer_install_dir(&path);
    let processes = discover_companion_exes(Some(&path), install_dir.as_deref());
    let running_procs = super::processes::running_processes();
    let running = running_procs.iter().any(|p| {
        processes
            .iter()
            .any(|name| name.eq_ignore_ascii_case(&p.name))
    });
    let local_icon = super::aiapps::extract_local_icon(&cleaned);
    Ok(InstalledAppInfo {
        id: format!("exe:{}", cleaned.to_ascii_lowercase()),
        name: clean_display_name("", Some(&path)),
        source: "custom".to_string(),
        target_kind: "exe".to_string(),
        target_value: cleaned,
        install_dir: install_dir.map(|d| d.to_string_lossy().into_owned()),
        processes,
        running,
        local_icon,
    })
}

#[cfg(not(windows))]
pub fn resolve_app_executables(_exe_path: &str) -> Result<InstalledAppInfo, String> {
    Err("Windows only".to_string())
}

#[cfg(windows)]
pub fn extract_icons_batch(targets: &[IconExtractTarget]) -> HashMap<String, String> {
    let mut out = HashMap::new();
    for item in targets {
        if item.key.is_empty() || item.target_value.is_empty() {
            continue;
        }
        let parsing = if item.target_kind.eq_ignore_ascii_case("aumid") {
            format!("shell:AppsFolder\\{}", item.target_value)
        } else {
            item.target_value.clone()
        };
        if let Some(icon) = super::aiapps::extract_local_icon(&parsing) {
            out.insert(item.key.clone(), icon);
        }
    }
    out
}

#[cfg(not(windows))]
pub fn extract_icons_batch(_targets: &[IconExtractTarget]) -> HashMap<String, String> {
    HashMap::new()
}

#[cfg(all(test, windows))]
mod tests {
    use super::*;

    #[test]
    fn noise_executables_and_shared_dirs_are_filtered() {
        assert!(is_noise_executable("Uninstall OpenCode.exe"));
        assert!(is_noise_executable("unins000.exe"));
        assert!(is_noise_executable("elevate.exe"));
        assert!(is_noise_executable("FlClash.exe"));
        assert!(is_noise_executable("FlClashCore.exe"));
        assert!(!is_noise_executable("OpenCode.exe"));
        assert!(!is_noise_executable("opencode-cli.exe"));
        assert!(!is_noise_executable("language_server.exe"));

        assert!(is_system_or_shared_dir(Path::new(r"C:\")));
        assert!(is_system_or_shared_dir(Path::new(r"C:\Windows\System32")));
        if let Ok(local) = std::env::var("LOCALAPPDATA") {
            assert!(is_system_or_shared_dir(Path::new(&format!(
                r"{local}\Programs"
            ))));
            assert!(!is_system_or_shared_dir(Path::new(&format!(
                r"{local}\Programs\ai.opencode.desktop"
            ))));
        }
    }

    #[test]
    fn discover_companion_exes_scans_dedicated_app_folder_safely() {
        let tmp = std::env::temp_dir().join(format!(
            "flclash_app_scan_test_{}",
            std::process::id()
        ));
        let _ = std::fs::remove_dir_all(&tmp);
        let res_dir = tmp.join("resources");
        std::fs::create_dir_all(&res_dir).unwrap();
        let main_exe = tmp.join("OpenCode.exe");
        std::fs::write(&main_exe, b"").unwrap();
        std::fs::write(tmp.join("Uninstall OpenCode.exe"), b"").unwrap();
        std::fs::write(res_dir.join("opencode-cli.exe"), b"").unwrap();
        std::fs::write(res_dir.join("elevate.exe"), b"").unwrap();

        let exes = discover_companion_exes(Some(&main_exe), Some(&tmp));
        let _ = std::fs::remove_dir_all(&tmp);

        assert_eq!(exes, vec!["OpenCode.exe", "opencode-cli.exe"]);
    }

    #[test]
    fn scan_installed_apps_discovers_windows_apps_rapidly() {
        let start = std::time::Instant::now();
        let apps = scan_installed_apps();
        let elapsed = start.elapsed();
        assert!(!apps.is_empty(), "expected installed apps on Windows");
        assert!(
            apps.iter()
                .all(|a| !a.processes.iter().any(|p| p.eq_ignore_ascii_case("FlClash.exe"))),
            "FlClash itself must be excluded"
        );
        eprintln!(
            "scan_installed_apps found {} apps in {:?} (sample: {:?})",
            apps.len(),
            elapsed,
            apps.iter()
                .take(8)
                .map(|a| format!("{} [{}] ({:?})", a.name, a.source, a.processes))
                .collect::<Vec<_>>()
        );
    }
}
