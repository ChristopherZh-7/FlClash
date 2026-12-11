use serde::{Deserialize, Serialize};
use std::collections::{HashMap, HashSet, VecDeque};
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
    const EXACT: &[&str] = &[
        "uninstall.exe",
        "uninst.exe",
        "unins000.exe",
        "unins001.exe",
        "setup.exe",
        "installer.exe",
        "update.exe",
        "updater.exe",
        "upgrade.exe",
        "squirrel.exe",
        "elevate.exe",
        "elevate-shim.exe",
        "elevation_service.exe",
        "elevated_tracing_service.exe",
        "createdump.exe",
        "crashpad_handler.exe",
        "crashreporter.exe",
        "notification_helper.exe",
        "notification_click_helper.exe",
        "openconsole.exe",
        "conhost.exe",
        "chrmstp.exe",
        "chrome_proxy.exe",
        "chrome_pwa_launcher.exe",
        "msedge_proxy.exe",
        "msedge_pwa_launcher.exe",
        "ie_to_edge_stub.exe",
        "pwahelper.exe",
        "cookie_exporter.exe",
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
        "appvlp.exe",
        "integrator.exe",
        "logcollector.exe",
        "cleanup_utils.exe",
    ];
    if EXACT.iter().any(|&x| x == lower) {
        return true;
    }
    lower.starts_with("unins")
        || lower.contains("uninstall")
        || lower.starts_with("vcredist")
        || lower.starts_with("crashpad")
        || lower.starts_with("appvdllsurrogate")
        || lower.starts_with("psexec")
        || lower.starts_with("drvinst")
        || lower.starts_with("setup_")
        || lower.contains("webview2setup")
        || lower.ends_with("-setup.exe")
        || lower.ends_with("_setup.exe")
        || lower.ends_with("setup.exe")
        || lower.ends_with("_updater.exe")
        || lower.ends_with("-updater.exe")
        || lower.ends_with("update.exe")
        || lower.ends_with("update_handler.exe")
        || lower.ends_with("installer.exe")
        || lower.ends_with("_proxy.exe")
}

/// Generic shared CLI/runtime binaries that should NEVER be auto-attached as
/// companion processes of an unrelated app (for example an Electron app
/// bundling a private `node.exe` or `pwsh.exe`), because matching them by name
/// would hijack every global `node.exe` / `pwsh.exe` process on the PC.
/// They are still allowed when they ARE the app's own primary executable or
/// match the app's own identity stem (e.g. `node.exe` for `Node.js`, `git.exe`
/// for `Git`, `python.exe` for `Python`).
fn is_generic_shared_runtime_exe(exe_name: &str) -> bool {
    let lower = exe_name.to_ascii_lowercase();
    matches!(
        lower.as_str(),
        "node.exe"
            | "pwsh.exe"
            | "python.exe"
            | "pythonw.exe"
            | "python3.exe"
            | "java.exe"
            | "javaw.exe"
            | "bash.exe"
            | "sh.exe"
            | "zsh.exe"
            | "git.exe"
            | "ssh.exe"
            | "scp.exe"
            | "sftp.exe"
            | "curl.exe"
            | "wget.exe"
            | "tar.exe"
            | "7z.exe"
            | "7za.exe"
            | "aria2c.exe"
            | "msedgewebview2.exe"
            | "dart.exe"
            | "dartvm.exe"
            | "adb.exe"
            | "esbuild.exe"
            | "nginx.exe"
            | "go.exe"
            | "cargo.exe"
            | "rustc.exe"
    )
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
        || lower.contains("language preferences")
}

fn normalize_path_key(path: &Path) -> String {
    path.to_string_lossy()
        .replace('/', "\\")
        .trim_end_matches('\\')
        .to_ascii_lowercase()
}

fn is_version_segment(seg: &str) -> bool {
    let s = seg.trim().to_ascii_lowercase();
    if s.is_empty() {
        return false;
    }
    if s.starts_with("app-")
        && s.as_bytes()
            .get(4)
            .is_some_and(|b| b.is_ascii_digit())
    {
        return true;
    }
    let body = s.strip_prefix('v').unwrap_or(&s);
    body.as_bytes()
        .first()
        .is_some_and(|b| b.is_ascii_digit())
        && body.contains('.')
        && body
            .bytes()
            .all(|b| b.is_ascii_alphanumeric() || matches!(b, b'.' | b'-' | b'_'))
}

fn is_internal_app_subdir(seg: &str) -> bool {
    let lower = seg.trim().to_ascii_lowercase();
    if is_version_segment(&lower) {
        return true;
    }
    matches!(
        lower.as_str(),
        "bin"
            | "cmd"
            | "app"
            | "application"
            | "current"
            | "main"
            | "root"
            | "resources"
            | "libexec"
            | "lib"
            | "x64"
            | "x86"
            | "win64"
            | "win32"
            | "amd64"
            | "arm64"
            | "client"
            | "desktop"
            | "runtime"
            | "platform"
            | "wslsettings"
            | "office16"
            | "office15"
            | "office14"
            | "office12"
            | "office11"
    )
}

fn is_multi_app_vendor_dir(dir: &Path) -> bool {
    let Some(parent) = dir.parent() else {
        return false;
    };
    let parent_norm = normalize_path_key(parent);
    let Some(name) = dir.file_name().and_then(|n| n.to_str()) else {
        return false;
    };
    let name_lower = name.to_ascii_lowercase();

    let is_program_container = [
        std::env::var("ProgramFiles").ok(),
        std::env::var("ProgramFiles(x86)").ok(),
        std::env::var("LOCALAPPDATA")
            .ok()
            .map(|r| format!(r"{r}\Programs")),
        std::env::var("ProgramData").ok(),
    ]
    .into_iter()
    .flatten()
    .any(|p| normalize_path_key(Path::new(&p)) == parent_norm);

    if !is_program_container {
        return false;
    }

    matches!(
        name_lower.as_str(),
        "microsoft"
            | "google"
            | "tencent"
            | "netease"
            | "vmware"
            | "adobe"
            | "jetbrains"
            | "autodesk"
            | "oracle"
            | "valve"
            | "epic games"
            | "atlassian"
            | "mozilla"
            | "bytedance"
            | "alibaba"
            | "kingsoft"
            | "python"
            | "common files"
    )
}

fn is_system_or_shared_dir(dir: &Path) -> bool {
    let norm = normalize_path_key(dir);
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
    .map(|p| normalize_path_key(Path::new(&p)))
    .collect();

    if blocked_exact.iter().any(|b| b == &norm) {
        return true;
    }
    if norm.ends_with(r"\windowsapps") || norm.ends_with(r"\bin") {
        return true;
    }
    if is_multi_app_vendor_dir(dir) {
        return true;
    }
    if let Ok(sys_root) = std::env::var("SystemRoot") {
        let sys_lower = normalize_path_key(Path::new(&sys_root));
        if norm == sys_lower || norm.starts_with(&format!(r"{sys_lower}\")) {
            return true;
        }
    }
    false
}

/// Checks whether a path belongs to installer caches, system services, shared
/// WebView2/Office ClickToRun runtimes, or build caches that should never be
/// surfaced as standalone user applications.
fn is_non_app_background_path(path: &Path) -> bool {
    let norm = normalize_path_key(path);
    if let Ok(sys_root) = std::env::var("SystemRoot") {
        let sys_lower = normalize_path_key(Path::new(&sys_root));
        if norm == sys_lower || norm.starts_with(&format!(r"{sys_lower}\")) {
            return true;
        }
    }
    norm.contains(r"\package cache\")
        || norm.contains(r"\common files\")
        || norm.contains(r"\windows defender\")
        || norm.contains(r"\edgewebview\")
        || norm.contains(r"\systemapps\")
        || norm.contains(r"\node_modules\")
        || norm.contains(r"\.cache\")
        || norm.contains(r"\appdata\local\temp\")
        || norm.contains(r"\temp\")
}

/// Normalizes an executable's directory up to its canonical application install
/// root so multiple shortcuts or sub-binaries of the same app (e.g. `Git\git-bash.exe`,
/// `Git\git-cmd.exe`, `Git\cmd\git-gui.exe`; `Microsoft Office\root\Office16\WINWORD.EXE`
/// & `EXCEL.EXE`; `WSL\wsl.exe` & `WSL\wslsettings\wslsettings.exe`;
/// `WindowsApps\<Pkg>\Subdir\App.exe`) collapse cleanly into ONE app root.
fn canonicalize_dir(dir: &Path) -> Option<PathBuf> {
    let norm = normalize_path_key(dir);
    if let Some(idx) = norm.find(r"\windowsapps\") {
        let after_start = idx + r"\windowsapps\".len();
        let raw_str = dir.to_string_lossy().replace('/', "\\");
        if raw_str.len() >= after_start {
            let rest = &raw_str[after_start..];
            let pkg_end = rest.find('\\').unwrap_or(rest.len());
            if pkg_end > 0 {
                return Some(PathBuf::from(&raw_str[..after_start + pkg_end]));
            }
        }
    }

    let mut cur = dir.to_path_buf();
    if is_system_or_shared_dir(&cur) {
        return None;
    }

    for _ in 0..4 {
        let seg = cur.file_name().and_then(|n| n.to_str()).unwrap_or("");
        if !is_internal_app_subdir(seg) {
            break;
        }
        let Some(parent) = cur.parent() else {
            break;
        };
        if is_system_or_shared_dir(parent) {
            break;
        }
        cur = parent.to_path_buf();
    }

    if is_system_or_shared_dir(&cur) {
        None
    } else {
        Some(cur)
    }
}

pub(crate) fn canonical_app_root(exe_path: &Path) -> Option<PathBuf> {
    canonicalize_dir(exe_path.parent()?)
}

fn infer_install_dir(exe_path: &Path) -> Option<PathBuf> {
    canonical_app_root(exe_path)
}

fn collect_runtime_owner_stems(name: &str, install_dir: Option<&Path>) -> HashSet<String> {
    let mut stems = HashSet::new();
    let mut push_tokens = |s: &str| {
        for tok in s
            .split(|c: char| !c.is_ascii_alphanumeric())
            .filter(|t| t.len() >= 2)
        {
            stems.insert(tok.to_ascii_lowercase());
        }
    };
    push_tokens(name);
    if let Some(dir) = install_dir.and_then(|d| d.file_name()).and_then(|n| n.to_str()) {
        push_tokens(dir);
    }
    stems
}

fn collect_identity_stems(name: &str, install_dir: Option<&Path>, primaries: &[PathBuf]) -> HashSet<String> {
    let mut stems = collect_runtime_owner_stems(name, install_dir);
    for p in primaries {
        if let Some(stem) = p.file_stem().and_then(|s| s.to_str()) {
            for tok in stem
                .split(|c: char| !c.is_ascii_alphanumeric())
                .filter(|t| t.len() >= 2)
            {
                stems.insert(tok.to_ascii_lowercase());
            }
        }
    }
    stems
}

fn exe_matches_identity(exe_name: &str, identity_stems: &HashSet<String>) -> bool {
    let stem = exe_name
        .strip_suffix(".exe")
        .or_else(|| exe_name.strip_suffix(".EXE"))
        .unwrap_or(exe_name)
        .to_ascii_lowercase();
    if identity_stems.contains(&stem) {
        return true;
    }
    identity_stems
        .iter()
        .any(|id| id.len() >= 3 && (stem.starts_with(id) || id.starts_with(&stem)))
}

/// Discovers companion `.exe` names inside a dedicated application directory
/// using breadth-first traversal (depth <= 3, bounded entries) so root and
/// depth-1 binaries always outrank deep helper trees, while filtering out
/// uninstallers, updaters, MSYS/SDK toolchains, and unrelated generic runtimes.
pub fn discover_companion_exes_for_app(
    primary_exes: &[PathBuf],
    install_dir: Option<&Path>,
    app_name_hint: &str,
) -> Vec<String> {
    let mut out = Vec::new();
    let mut seen = HashSet::new();

    for main in primary_exes {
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

    let runtime_owner_stems = collect_runtime_owner_stems(app_name_hint, Some(root));
    let identity_stems = collect_identity_stems(app_name_hint, Some(root), primary_exes);

    let mut visited_entries = 0usize;
    let mut queue: VecDeque<(PathBuf, usize)> = VecDeque::new();
    queue.push_back((root.to_path_buf(), 0));
    let mut by_depth: [Vec<String>; 4] = [Vec::new(), Vec::new(), Vec::new(), Vec::new()];

    while let Some((dir, depth)) = queue.pop_front() {
        let Ok(rd) = std::fs::read_dir(&dir) else {
            continue;
        };
        let mut child_dirs = Vec::new();
        for entry in rd.flatten() {
            visited_entries += 1;
            if visited_entries > 600 {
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
                            | "usr"
                            | "ucrt64"
                            | "mingw64"
                            | "mingw32"
                            | "libexec"
                            | "examples"
                            | "example"
                            | "samples"
                            | "sample"
                            | "test"
                            | "tests"
                            | "docs"
                            | "doc"
                            | "redist"
                            | "vcredist"
                            | "installer"
                            | "installers"
                            | "setup"
                            | "backup"
                            | "backups"
                            | "updates"
                            | "update"
                            | "packages"
                            | "sdk"
                            | "include"
                            | "share"
                            | "man"
                    ) {
                        child_dirs.push(path);
                    }
                }
            } else if ft.is_file() {
                let name = entry.file_name().to_string_lossy().into_owned();
                if is_noise_executable(&name) {
                    continue;
                }
                if is_generic_shared_runtime_exe(&name)
                    && !exe_matches_identity(&name, &runtime_owner_stems)
                {
                    continue;
                }
                if seen.insert(name.to_ascii_lowercase()) {
                    by_depth[depth.min(3)].push(name);
                }
            }
        }
        child_dirs.sort_by_key(|p| {
            p.file_name()
                .map(|n| n.to_string_lossy().to_ascii_lowercase())
                .unwrap_or_default()
        });
        for cd in child_dirs {
            queue.push_back((cd, depth + 1));
        }
        if visited_entries > 600 {
            break;
        }
    }

    const MAX_EXES: usize = 12;
    for bucket in &mut by_depth {
        // Within each depth level, rank exes whose stem matches the app name first,
        // then alphabetical.
        bucket.sort_by(|a, b| {
            let a_rel = exe_matches_identity(a, &identity_stems);
            let b_rel = exe_matches_identity(b, &identity_stems);
            b_rel
                .cmp(&a_rel)
                .then_with(|| a.to_ascii_lowercase().cmp(&b.to_ascii_lowercase()))
        });
        for name in bucket.drain(..) {
            if out.len() >= MAX_EXES {
                break;
            }
            out.push(name);
        }
        if out.len() >= MAX_EXES {
            break;
        }
    }

    out
}

pub fn discover_companion_exes(main_exe: Option<&Path>, install_dir: Option<&Path>) -> Vec<String> {
    let primaries: Vec<PathBuf> = main_exe.into_iter().map(Path::to_path_buf).collect();
    discover_companion_exes_for_app(&primaries, install_dir, "")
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

#[cfg(windows)]
fn resolve_squirrel_target(update_exe: &Path, args: &str) -> Option<PathBuf> {
    let parent = update_exe.parent()?;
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

#[derive(Clone, Debug)]
struct DesktopCandidate {
    name: String,
    source: &'static str,
    target_exe: PathBuf,
    install_dir: Option<PathBuf>,
    has_args: bool,
}

fn score_desktop_candidate(c: &DesktopCandidate, root_folder_name: &str) -> i32 {
    let mut score = 0i32;
    if c.source == "startMenu" {
        score += 40;
    }
    if !c.has_args {
        score += 10;
    }
    let name_lower = c.name.to_ascii_lowercase();
    let root_lower = root_folder_name.to_ascii_lowercase();
    let exe_stem = c
        .target_exe
        .file_stem()
        .map(|s| s.to_string_lossy().to_ascii_lowercase())
        .unwrap_or_default();

    if !root_lower.is_empty() {
        if name_lower == root_lower {
            score += 45;
        } else if name_lower.starts_with(&root_lower) {
            score += 20;
        }
        if exe_stem == root_lower
            || root_lower.contains(&exe_stem) && exe_stem.len() >= 3
            || exe_stem.starts_with(&root_lower) && root_lower.len() >= 3
        {
            score += 30;
        }
    }

    // Prefer executables directly in the canonical root over nested sub-tools.
    if let (Some(dir), Some(parent)) = (c.install_dir.as_deref(), c.target_exe.parent()) {
        if normalize_path_key(dir) == normalize_path_key(parent) {
            score += 15;
        }
    }

    // Penalize secondary/utility shortcuts inside a multi-shortcut suite.
    for kw in [
        "settings",
        "preferences",
        "editor",
        "idle",
        "config",
        "diagnostic",
        "command prompt",
        "console",
        "helper",
        "service",
        "server",
        "daemon",
        "clicktorun",
        "setlang",
    ] {
        if name_lower.contains(kw) || exe_stem.contains(kw) {
            score -= 40;
        }
    }
    if name_lower.contains("cmd") || name_lower.contains("gui") {
        score -= 10;
    }
    if name_lower.contains('(') && !name_lower.contains("64-bit") && !name_lower.contains("32-bit") {
        // e.g. `Alacritty (Ubuntu)` pointing to `wslg.exe`
        score -= 25;
    }
    score
}

fn choose_merged_display_name(
    candidates: &[DesktopCandidate],
    winner: &DesktopCandidate,
    root_dir: Option<&Path>,
) -> String {
    if candidates.len() <= 1 {
        return winner.name.clone();
    }
    let Some(root_name) = root_dir
        .and_then(|d| d.file_name())
        .and_then(|n| n.to_str())
        .map(str::trim)
        .filter(|s| !s.is_empty())
    else {
        return winner.name.clone();
    };
    let root_lower = root_name.to_ascii_lowercase();
    let winner_lower = winner.name.to_ascii_lowercase();

    // If the winner already matches the root name exactly (e.g. `WSL`), or is a
    // clean product name starting with the root name while siblings are secondary
    // tools (e.g. `VMware Workstation Pro` + `Virtual Network Editor`), keep it
    // unless multiple sibling shortcuts ALL share `<root> <variant>` (e.g.
    // `Git Bash`, `Git CMD`, `Git GUI` -> collapse to `Git`).
    let prefix_with_space = format!("{root_lower} ");
    let distinct_prefixed_variants: HashSet<String> = candidates
        .iter()
        .filter(|c| c.source == "startMenu")
        .map(|c| c.name.trim().to_ascii_lowercase())
        .filter(|n| n.starts_with(&prefix_with_space))
        .collect();
    if distinct_prefixed_variants.len() >= 2 {
        return root_name.to_string();
    }

    let root_compact: String = root_lower
        .chars()
        .filter(|c| c.is_ascii_alphanumeric())
        .collect();
    let winner_compact: String = winner_lower
        .chars()
        .filter(|c| c.is_ascii_alphanumeric())
        .collect();

    if winner_lower == root_lower
        || winner_lower.starts_with(&root_lower)
        || (!root_compact.is_empty() && winner_compact.starts_with(&root_compact))
    {
        return winner.name.clone();
    }

    // Multi-app suites in a named root directory (e.g. `Word`, `Excel`,
    // `PowerPoint`, `OneNote` under `Microsoft Office`): if >= 2 start-menu
    // entries have completely distinct names not matching the root folder,
    // label the unified bundle after the canonical root folder (`Microsoft Office`)
    // provided the folder name looks human-readable (not a reverse-DNS/package id).
    let start_menu_names: HashSet<String> = candidates
        .iter()
        .filter(|c| c.source == "startMenu")
        .map(|c| c.name.trim().to_ascii_lowercase())
        .collect();
    let looks_human_folder = !root_name.contains('.')
        && !root_name.contains('_')
        && root_name.chars().any(|c| c.is_ascii_alphabetic());
    if start_menu_names.len() >= 2
        && looks_human_folder
        && !start_menu_names.iter().any(|n| n.contains(&root_lower))
    {
        return root_name.to_string();
    }

    winner.name.clone()
}

fn consolidate_desktop_candidates(
    candidates: Vec<DesktopCandidate>,
    running_names: &HashSet<String>,
) -> Vec<InstalledAppInfo> {
    let mut by_root: HashMap<String, Vec<DesktopCandidate>> = HashMap::new();
    let mut ungrouped: Vec<DesktopCandidate> = Vec::new();

    for cand in candidates {
        if let Some(dir) = cand.install_dir.as_deref() {
            let key = normalize_path_key(dir);
            if !key.is_empty() {
                by_root.entry(key).or_default().push(cand);
                continue;
            }
        }
        ungrouped.push(cand);
    }

    let mut groups: Vec<Vec<DesktopCandidate>> = by_root.into_values().collect();
    for single in ungrouped {
        groups.push(vec![single]);
    }

    let mut out = Vec::new();
    for mut group in groups {
        let root_dir = group.first().and_then(|c| c.install_dir.clone());
        let root_folder_name = root_dir
            .as_deref()
            .and_then(|d| d.file_name())
            .and_then(|n| n.to_str())
            .unwrap_or("")
            .to_string();

        group.sort_by(|a, b| {
            score_desktop_candidate(b, &root_folder_name)
                .cmp(&score_desktop_candidate(a, &root_folder_name))
                .then_with(|| a.name.to_ascii_lowercase().cmp(&b.name.to_ascii_lowercase()))
        });

        let winner = &group[0];
        let display_name = choose_merged_display_name(&group, winner, root_dir.as_deref());

        // Collect every distinct primary executable from the merged shortcuts first
        // (skipping ClickToRun / background executables when real GUI apps exist).
        let mut primary_exes: Vec<PathBuf> = Vec::new();
        let mut seen_primary: HashSet<String> = HashSet::new();
        for item in &group {
            if is_non_app_background_path(&item.target_exe) && group.len() > 1 {
                continue;
            }
            let key = normalize_path_key(&item.target_exe);
            if seen_primary.insert(key) {
                primary_exes.push(item.target_exe.clone());
            }
        }
        if primary_exes.is_empty() {
            primary_exes.push(winner.target_exe.clone());
        }

        let processes =
            discover_companion_exes_for_app(&primary_exes, root_dir.as_deref(), &display_name);
        if processes.is_empty() {
            continue;
        }
        let running = processes
            .iter()
            .any(|p| running_names.contains(&p.to_ascii_lowercase()));
        let target_str = winner.target_exe.to_string_lossy().into_owned();
        let source = if group.iter().any(|c| c.source == "startMenu") {
            "startMenu"
        } else {
            winner.source
        };
        let id = root_dir
            .as_deref()
            .map(|d| format!("dir:{}", normalize_path_key(d)))
            .unwrap_or_else(|| format!("exe:{}", target_str.to_ascii_lowercase()));

        out.push(InstalledAppInfo {
            id,
            name: display_name,
            source: source.to_string(),
            target_kind: "exe".to_string(),
            target_value: target_str,
            install_dir: root_dir.map(|d| d.to_string_lossy().into_owned()),
            processes,
            running,
            local_icon: None,
        });
    }

    out
}

#[cfg(windows)]
fn scan_start_menu_candidates() -> Vec<DesktopCandidate> {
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
                if !target_exe.is_file() || is_non_app_background_path(&target_exe) {
                    continue;
                }
                let exe_name = target_exe
                    .file_name()
                    .and_then(|n| n.to_str())
                    .unwrap_or("");
                if is_noise_executable(exe_name) {
                    continue;
                }

                let install_dir = infer_install_dir(&target_exe);
                found.push(DesktopCandidate {
                    name: clean_display_name(&shortcut_name, Some(&target_exe)),
                    source: "startMenu",
                    target_exe,
                    install_dir,
                    has_args: !args.trim().is_empty(),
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
    const SKIP_PREFIXES: [&str; 31] = [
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
        "microsoft.widgetsplatformruntime",
        "microsoft.startexperiencesapp",
        "microsoft.desktopappinstaller",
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
        let processes = discover_companion_exes_for_app(&[], install_path.as_deref(), trimmed_name);
        if processes.is_empty() {
            continue;
        }
        let running = processes
            .iter()
            .any(|p| running_names.contains(&p.to_ascii_lowercase()));

        found.push(InstalledAppInfo {
            id: format!("store:{}", family.to_ascii_lowercase()),
            name: trimmed_name.to_string(),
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
fn scan_uninstall_registry_candidates() -> Vec<DesktopCandidate> {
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
                .filter(|p| p.is_dir() && !is_non_app_background_path(p))
                .and_then(|p| canonicalize_dir(&p));

            let main_exe = icon_exe.filter(|p| {
                !is_non_app_background_path(p)
                    && p.file_name()
                        .and_then(|n| n.to_str())
                        .is_some_and(|n| !is_noise_executable(n))
            });
            let install_dir = loc_dir
                .or_else(|| main_exe.as_deref().and_then(infer_install_dir))
                .and_then(|d| {
                    if is_system_or_shared_dir(&d) || is_non_app_background_path(&d) {
                        None
                    } else {
                        Some(d)
                    }
                });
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
            if is_non_app_background_path(&target_exe) {
                continue;
            }

            found.push(DesktopCandidate {
                name: clean_display_name(&name, Some(&target_exe)),
                source: "registry",
                target_exe,
                install_dir,
                has_args: false,
            });
        }
        unsafe { RegCloseKey(h_parent) };
    }
    found
}

#[cfg(windows)]
fn is_shell_or_service_root_name(name: &str) -> bool {
    let lower = name.to_ascii_lowercase();
    matches!(
        lower.as_str(),
        "explorer.exe"
            | "svchost.exe"
            | "services.exe"
            | "wininit.exe"
            | "smss.exe"
            | "csrss.exe"
            | "lsass.exe"
            | "sihost.exe"
            | "taskhostw.exe"
            | "runtimebroker.exe"
            | "cmd.exe"
            | "powershell.exe"
            | "pwsh.exe"
            | "windowsterminal.exe"
            | "conhost.exe"
            | "wsl.exe"
    )
}

#[cfg(windows)]
fn is_standalone_running_app_path(path: &Path) -> bool {
    if is_non_app_background_path(path) {
        return false;
    }
    let norm = normalize_path_key(path);
    // WindowsApps entries not already discovered via GetAppListEntries are
    // background framework/shell hosts (WidgetBoard, WidgetService,
    // MicrosoftStartFeedProvider, WindowsPackageManagerServer, etc.).
    if norm.contains(r"\windowsapps\") {
        return false;
    }
    // Skip dev toolchains, SDK caches, AppData roaming plugins, and scratch workdirs
    // as standalone apps (they are either attached to their parent app via process
    // tree or can be picked via Custom Process Rule -> Pick Running Process).
    if norm.contains(r"\appdata\roaming\")
        || norm.contains(r"\sdk\")
        || norm.contains(r"\codex\")
        || norm.contains(r"\.cargo\")
        || norm.contains(r"\.rustup\")
        || norm.contains(r"\.local\")
    {
        return false;
    }
    let allowed_roots: Vec<String> = [
        std::env::var("ProgramFiles").ok(),
        std::env::var("ProgramFiles(x86)").ok(),
        std::env::var("LOCALAPPDATA")
            .ok()
            .map(|r| format!(r"{r}\Programs")),
    ]
    .into_iter()
    .flatten()
    .map(|p| format!("{}\\", normalize_path_key(Path::new(&p))))
    .collect();

    allowed_roots.iter().any(|root| norm.starts_with(root))
}

#[cfg(windows)]
pub fn scan_installed_apps() -> Vec<InstalledAppInfo> {
    let proc_tree = super::processes::running_process_tree();
    let running_names: HashSet<String> = proc_tree
        .iter()
        .map(|p| p.name.to_ascii_lowercase())
        .collect();

    // 1. Consolidate Start Menu + Uninstall Registry desktop apps by canonical app root.
    let mut desktop_candidates = scan_start_menu_candidates();
    desktop_candidates.extend(scan_uninstall_registry_candidates());
    let desktop_apps = consolidate_desktop_candidates(desktop_candidates, &running_names);

    // 2. Scan Microsoft Store / MSIX packages (with real AppListEntries).
    let store_apps = scan_store_apps(&running_names);

    let mut merged: Vec<InstalledAppInfo> = Vec::new();
    let mut seen_target: HashSet<String> = HashSet::new();
    let mut seen_root: HashSet<String> = HashSet::new();
    let mut proc_to_app_idx: HashMap<String, usize> = HashMap::new();
    let mut root_prefixes: Vec<(String, usize)> = Vec::new();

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
            let root_key = app
                .install_dir
                .as_deref()
                .map(|d| normalize_path_key(Path::new(d)))
                .unwrap_or_default();
            if !root_key.is_empty() && !seen_root.insert(root_key.clone()) {
                return;
            }
            let idx = merged.len();
            if !root_key.is_empty() {
                root_prefixes.push((format!("{root_key}\\"), idx));
            }
            for p in &app.processes {
                proc_to_app_idx.entry(p.to_ascii_lowercase()).or_insert(idx);
            }
            merged.push(app);
        };

        for app in desktop_apps {
            insert(app);
        }
        for app in store_apps {
            insert(app);
        }
    }

    // 3. Process-tree child attachment: attach running sidecar/plugin child
    //    processes (e.g. WeChatAppEx.exe & shareSender.exe -> WeChat;
    //    opencode-pty.exe -> OpenCode) directly into their owning app!
    let by_pid: HashMap<u32, &super::processes::ProcessTreeNode> =
        proc_tree.iter().map(|n| (n.pid, n)).collect();

    let find_owning_app = |node: &super::processes::ProcessTreeNode,
                           proc_map: &HashMap<String, usize>,
                           roots: &[(String, usize)]|
     -> Option<usize> {
        let lower_name = node.name.to_ascii_lowercase();
        if let Some(&idx) = proc_map.get(&lower_name) {
            return Some(idx);
        }
        if !node.exe_path.is_empty() {
            let lower_path = node.exe_path.replace('/', "\\").to_ascii_lowercase();
            if let Some((_, idx)) = roots.iter().find(|(pfx, _)| lower_path.starts_with(pfx)) {
                return Some(*idx);
            }
        }
        None
    };

    let mut attached_proc_names: HashSet<String> = HashSet::new();
    for node in &proc_tree {
        let lower_name = node.name.to_ascii_lowercase();
        if !lower_name.ends_with(".exe")
            || is_noise_executable(&node.name)
            || is_generic_shared_runtime_exe(&node.name)
            || is_shell_or_service_root_name(&node.name)
        {
            continue;
        }
        if find_owning_app(node, &proc_to_app_idx, &root_prefixes).is_some() {
            continue;
        }
        // Walk up ancestor PIDs (max 6 hops) to find an owning installed app.
        let mut cur_ppid = node.parent_pid;
        let mut visited_pids = HashSet::new();
        visited_pids.insert(node.pid);
        for _ in 0..6 {
            if cur_ppid == 0 || !visited_pids.insert(cur_ppid) {
                break;
            }
            let Some(parent) = by_pid.get(&cur_ppid) else {
                break;
            };
            if is_shell_or_service_root_name(&parent.name) {
                break;
            }
            if let Some(app_idx) = find_owning_app(parent, &proc_to_app_idx, &root_prefixes) {
                let app = &mut merged[app_idx];
                if !app
                    .processes
                    .iter()
                    .any(|p| p.eq_ignore_ascii_case(&node.name))
                {
                    app.processes.push(node.name.clone());
                }
                app.running = true;
                proc_to_app_idx.insert(lower_name.clone(), app_idx);
                attached_proc_names.insert(lower_name);
                break;
            }
            cur_ppid = parent.parent_pid;
        }
    }

    // 4. Add remaining standalone running desktop apps (e.g. DingTalk installed
    //    without a parsed Start Menu shortcut), grouped by canonical app root,
    //    while skipping OS services/frameworks/dev CLI noise.
    let mut running_by_root: HashMap<String, Vec<super::processes::ProcessTreeNode>> =
        HashMap::new();
    let mut seen_running_exe: HashSet<String> = HashSet::new();

    for node in &proc_tree {
        if node.exe_path.is_empty()
            || is_noise_executable(&node.name)
            || is_generic_shared_runtime_exe(&node.name)
            || is_shell_or_service_root_name(&node.name)
        {
            continue;
        }
        let lower_name = node.name.to_ascii_lowercase();
        if proc_to_app_idx.contains_key(&lower_name) || attached_proc_names.contains(&lower_name) {
            continue;
        }
        // Skip Windows services spawned directly by svchost.exe / services.exe.
        if let Some(parent) = by_pid.get(&node.parent_pid) {
            let p_low = parent.name.to_ascii_lowercase();
            if p_low == "svchost.exe" || p_low == "services.exe" {
                continue;
            }
        }
        let exe_path = PathBuf::from(&node.exe_path);
        if !is_standalone_running_app_path(&exe_path) {
            continue;
        }
        let lower_path = normalize_path_key(&exe_path);
        if root_prefixes
            .iter()
            .any(|(pfx, _)| lower_path.starts_with(pfx))
        {
            continue;
        }
        if !seen_running_exe.insert(lower_path.clone()) {
            continue;
        }
        let root_key = canonical_app_root(&exe_path)
            .map(|r| normalize_path_key(&r))
            .unwrap_or_else(|| lower_path.clone());
        running_by_root
            .entry(root_key)
            .or_default()
            .push(node.clone());
    }

    for (_root_key, nodes) in running_by_root {
        let first = &nodes[0];
        let first_exe = PathBuf::from(&first.exe_path);
        let install_dir = canonical_app_root(&first_exe);
        let mut procs = Vec::new();
        let mut seen = HashSet::new();
        for n in &nodes {
            if seen.insert(n.name.to_ascii_lowercase()) {
                procs.push(n.name.clone());
            }
        }
        let display_name = clean_display_name("", Some(&first_exe));
        let target_key = format!("exe:{}", first.exe_path.to_ascii_lowercase());
        if !seen_target.insert(target_key) {
            continue;
        }
        merged.push(InstalledAppInfo {
            id: install_dir
                .as_deref()
                .map(|d| format!("dir:{}", normalize_path_key(d)))
                .unwrap_or_else(|| format!("exe:{}", first.exe_path.to_ascii_lowercase())),
            name: display_name,
            source: "running".to_string(),
            target_kind: "exe".to_string(),
            target_value: first.exe_path.clone(),
            install_dir: install_dir.map(|d| d.to_string_lossy().into_owned()),
            processes: procs,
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
    let display_name = clean_display_name("", Some(&path));
    let processes =
        discover_companion_exes_for_app(&[path.clone()], install_dir.as_deref(), &display_name);
    let running_procs = super::processes::running_processes();
    let running = running_procs.iter().any(|p| {
        processes
            .iter()
            .any(|name| name.eq_ignore_ascii_case(&p.name))
    });
    let local_icon = super::aiapps::extract_local_icon(&cleaned);
    Ok(InstalledAppInfo {
        id: format!("exe:{}", cleaned.to_ascii_lowercase()),
        name: display_name,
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
        assert!(is_noise_executable("WeixinUpdate.exe"));
        assert!(is_noise_executable("MicrosoftEdgeWebview2Setup.exe"));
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
    fn canonical_app_root_collapses_subdirectories_and_versions() {
        assert_eq!(
            canonical_app_root(Path::new(r"C:\Program Files\Git\cmd\git-gui.exe")),
            Some(PathBuf::from(r"C:\Program Files\Git"))
        );
        assert_eq!(
            canonical_app_root(Path::new(r"C:\Program Files\Git\git-bash.exe")),
            Some(PathBuf::from(r"C:\Program Files\Git"))
        );
        assert_eq!(
            canonical_app_root(Path::new(
                r"C:\Program Files\Microsoft Office\root\Office16\WINWORD.EXE"
            )),
            Some(PathBuf::from(r"C:\Program Files\Microsoft Office"))
        );
        assert_eq!(
            canonical_app_root(Path::new(
                r"C:\Program Files\WSL\wslsettings\wslsettings.exe"
            )),
            Some(PathBuf::from(r"C:\Program Files\WSL"))
        );
        assert_eq!(
            canonical_app_root(Path::new(
                r"C:\Program Files (x86)\Microsoft\Copilot\Application\158.0.4370.61\copilotapp.exe"
            )),
            Some(PathBuf::from(r"C:\Program Files (x86)\Microsoft\Copilot"))
        );
        assert_eq!(
            canonical_app_root(Path::new(
                r"C:\Program Files (x86)\DingDing\main\current\DingTalk.exe"
            )),
            Some(PathBuf::from(r"C:\Program Files (x86)\DingDing"))
        );
    }

    #[test]
    fn consolidate_merges_git_shortcuts_into_single_app() {
        let tmp = std::env::temp_dir().join(format!(
            "flclash_git_merge_test_{}",
            std::process::id()
        ));
        let _ = std::fs::remove_dir_all(&tmp);
        let git_root = tmp.join("Git");
        let cmd_dir = git_root.join("cmd");
        let usr_libexec = git_root.join("usr").join("libexec");
        std::fs::create_dir_all(&cmd_dir).unwrap();
        std::fs::create_dir_all(&usr_libexec).unwrap();
        std::fs::write(git_root.join("git-bash.exe"), b"").unwrap();
        std::fs::write(git_root.join("git-cmd.exe"), b"").unwrap();
        std::fs::write(cmd_dir.join("git-gui.exe"), b"").unwrap();
        std::fs::write(cmd_dir.join("git.exe"), b"").unwrap();
        std::fs::write(cmd_dir.join("git-lfs.exe"), b"").unwrap();
        std::fs::write(usr_libexec.join("frcode.exe"), b"").unwrap();
        std::fs::write(usr_libexec.join("getprocaddr32.exe"), b"").unwrap();

        let candidates = vec![
            DesktopCandidate {
                name: "Git Bash".to_string(),
                source: "startMenu",
                target_exe: git_root.join("git-bash.exe"),
                install_dir: Some(git_root.clone()),
                has_args: false,
            },
            DesktopCandidate {
                name: "Git CMD".to_string(),
                source: "startMenu",
                target_exe: git_root.join("git-cmd.exe"),
                install_dir: Some(git_root.clone()),
                has_args: false,
            },
            DesktopCandidate {
                name: "Git GUI".to_string(),
                source: "startMenu",
                target_exe: cmd_dir.join("git-gui.exe"),
                install_dir: Some(git_root.clone()),
                has_args: false,
            },
        ];

        let apps = consolidate_desktop_candidates(candidates, &HashSet::new());
        let _ = std::fs::remove_dir_all(&tmp);

        assert_eq!(apps.len(), 1);
        assert_eq!(apps[0].name, "Git");
        assert!(apps[0].processes.iter().any(|p| p.eq_ignore_ascii_case("git.exe")));
        assert!(apps[0].processes.iter().any(|p| p.eq_ignore_ascii_case("git-bash.exe")));
        assert!(apps[0].processes.iter().any(|p| p.eq_ignore_ascii_case("git-gui.exe")));
        assert!(!apps[0].processes.iter().any(|p| p.eq_ignore_ascii_case("frcode.exe")));
        assert!(!apps[0].processes.iter().any(|p| p.eq_ignore_ascii_case("getprocaddr32.exe")));
    }

    #[test]
    fn discover_companion_exes_skips_unrelated_generic_runtimes() {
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
        std::fs::write(res_dir.join("node.exe"), b"").unwrap();
        std::fs::write(res_dir.join("pwsh.exe"), b"").unwrap();
        std::fs::write(res_dir.join("elevate.exe"), b"").unwrap();

        let exes = discover_companion_exes(Some(&main_exe), Some(&tmp));
        let _ = std::fs::remove_dir_all(&tmp);

        assert_eq!(exes, vec!["OpenCode.exe", "opencode-cli.exe"]);
    }

    #[test]
    fn scan_installed_apps_discovers_clean_grouped_windows_apps() {
        let start = std::time::Instant::now();
        let apps = scan_installed_apps();
        let elapsed = start.elapsed();
        assert!(!apps.is_empty(), "expected installed apps on Windows");
        assert!(
            apps.iter()
                .all(|a| !a.processes.iter().any(|p| p.eq_ignore_ascii_case("FlClash.exe"))),
            "FlClash itself must be excluded"
        );
        assert!(
            apps.iter()
                .all(|a| !a.name.eq_ignore_ascii_case("WidgetBoard")
                    && !a.name.eq_ignore_ascii_case("WidgetService")),
            "Windows system Widget hosts should not appear as standalone apps"
        );
        let edge_count = apps
            .iter()
            .filter(|a| a.name.eq_ignore_ascii_case("Microsoft Edge"))
            .count();
        assert!(edge_count <= 1, "Microsoft Edge should not be duplicated");
        if let Some(git) = apps.iter().find(|a| a.name.eq_ignore_ascii_case("Git")) {
            assert!(
                git.processes.iter().any(|p| p.eq_ignore_ascii_case("git.exe")),
                "Git should include git.exe"
            );
            assert!(
                !git.processes.iter().any(|p| p.eq_ignore_ascii_case("bash.exe")),
                "Git should not include generic bash.exe"
            );
        }
        eprintln!(
            "scan_installed_apps found {} apps in {:?}:",
            apps.len(),
            elapsed
        );
        for app in &apps {
            eprintln!(
                "  [{}] {} run={} procs={:?}",
                app.source, app.name, app.running, app.processes
            );
        }
    }
}
