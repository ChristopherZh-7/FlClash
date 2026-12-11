use serde::{Deserialize, Serialize};

#[derive(Deserialize, Clone, Debug)]
#[serde(tag = "type", rename_all = "lowercase")]
pub enum InstallSourceSpec {
    Store { family: String, app_id: String },
    Exe { path: String },
}

#[derive(Deserialize, Clone, Debug)]
pub struct AiAppDetectSpec {
    pub id: String,
    pub install: Vec<InstallSourceSpec>,
    pub processes: Vec<String>,
}

#[derive(Serialize, Clone, Debug, PartialEq, Eq)]
#[serde(rename_all = "camelCase")]
pub struct AiAppDetectResult {
    pub id: String,
    pub installed: bool,
    pub running: bool,
    pub target_kind: Option<String>,
    pub target_value: Option<String>,
    pub local_icon: Option<String>,
}

#[cfg(windows)]
const EXE_ROOTS: [&str; 5] = [
    "%LOCALAPPDATA%",
    "%PROGRAMFILES%",
    "%PROGRAMFILES(X86)%",
    "%APPDATA%",
    "%USERPROFILE%",
];

#[cfg(windows)]
fn env_name(root: &str) -> &'static str {
    match root {
        "%LOCALAPPDATA%" => "LOCALAPPDATA",
        "%PROGRAMFILES%" => "ProgramFiles",
        "%PROGRAMFILES(X86)%" => "ProgramFiles(x86)",
        "%USERPROFILE%" => "USERPROFILE",
        _ => "APPDATA",
    }
}

#[cfg(windows)]
fn expand_exe(path: &str) -> Option<std::path::PathBuf> {
    let root = EXE_ROOTS.iter().find(|r| {
        path.len() > r.len() + 1
            && path.is_char_boundary(r.len())
            && path[..r.len()].eq_ignore_ascii_case(r)
            && path.as_bytes()[r.len()] == b'\\'
    })?;
    if path.contains("..") || !path.to_ascii_lowercase().ends_with(".exe") {
        return None;
    }
    let base = std::env::var(env_name(root)).ok()?;
    Some(std::path::PathBuf::from(format!(
        "{}{}",
        base.trim_end_matches('\\'),
        &path[root.len()..]
    )))
}

#[cfg(windows)]
fn has_store_package(family: &str) -> bool {
    use windows::core::HSTRING;
    use windows::Management::Deployment::PackageManager;

    let Ok(pm) = PackageManager::new() else {
        return false;
    };
    pm.FindPackagesByUserSecurityIdPackageFamilyName(&HSTRING::new(), &HSTRING::from(family))
        .ok()
        .and_then(|it| it.First().ok())
        .is_some_and(|it| it.HasCurrent().unwrap_or(false))
}

#[cfg(windows)]
pub(crate) fn extract_local_icon(parsing_name: &str) -> Option<String> {
    use std::collections::HashMap;
    use std::sync::{Mutex, OnceLock};

    static CACHE: OnceLock<Mutex<HashMap<String, Option<String>>>> = OnceLock::new();
    let cache = CACHE.get_or_init(Default::default);
    if let Some(hit) = cache.lock().unwrap_or_else(|e| e.into_inner()).get(parsing_name) {
        return hit.clone();
    }
    let icon = extract_png_icon(parsing_name).map(|png| {
        use base64::Engine;
        format!(
            "data:image/png;base64,{}",
            base64::engine::general_purpose::STANDARD.encode(png)
        )
    });
    cache
        .lock()
        .unwrap_or_else(|e| e.into_inner())
        .insert(parsing_name.to_string(), icon.clone());
    icon
}

#[cfg(windows)]
fn extract_png_icon(parsing_name: &str) -> Option<Vec<u8>> {
    use windows::core::HSTRING;
    use windows::Win32::Foundation::SIZE;
    use windows::Win32::Graphics::Gdi::{
        DeleteObject, GetDC, GetDIBits, GetObjectW, ReleaseDC, BITMAP, BITMAPINFO,
        BITMAPINFOHEADER, BI_RGB, DIB_RGB_COLORS,
    };
    use windows::Win32::System::Com::{
        CoInitializeEx, CoUninitialize, IBindCtx, COINIT_APARTMENTTHREADED,
    };
    use windows::Win32::UI::Shell::{
        IShellItemImageFactory, SHCreateItemFromParsingName, SIIGBF_ICONONLY,
    };

    unsafe {
        let com = CoInitializeEx(None, COINIT_APARTMENTTHREADED).is_ok();
        let result = (|| {
            let factory: IShellItemImageFactory =
                SHCreateItemFromParsingName(&HSTRING::from(parsing_name), None::<&IBindCtx>)
                    .ok()?;
            let hbm = factory
                .GetImage(SIZE { cx: 96, cy: 96 }, SIIGBF_ICONONLY)
                .ok()?;
            let mut bm = BITMAP::default();
            let ok = GetObjectW(
                hbm.into(),
                std::mem::size_of::<BITMAP>() as i32,
                Some(&mut bm as *mut _ as *mut _),
            ) != 0;
            let (w, h) = (bm.bmWidth, bm.bmHeight.abs());
            if !ok || w <= 0 || h <= 0 {
                let _ = DeleteObject(hbm.into());
                return None;
            }
            let mut bmi = BITMAPINFO {
                bmiHeader: BITMAPINFOHEADER {
                    biSize: std::mem::size_of::<BITMAPINFOHEADER>() as u32,
                    biWidth: w,
                    biHeight: -h,
                    biPlanes: 1,
                    biBitCount: 32,
                    biCompression: BI_RGB.0,
                    ..Default::default()
                },
                ..Default::default()
            };
            let mut buf = vec![0u8; (w as usize) * (h as usize) * 4];
            let dc = GetDC(None);
            let lines = GetDIBits(
                dc,
                hbm,
                0,
                h as u32,
                Some(buf.as_mut_ptr().cast()),
                &mut bmi,
                DIB_RGB_COLORS,
            );
            ReleaseDC(None, dc);
            let _ = DeleteObject(hbm.into());
            if lines == 0 {
                return None;
            }
            let rgba = bgra_to_rgba(buf);
            encode_png(w as u32, h as u32, &rgba)
        })();
        if com {
            CoUninitialize();
        }
        result
    }
}

#[cfg(windows)]
fn bgra_to_rgba(mut px: Vec<u8>) -> Vec<u8> {
    let no_alpha = px.chunks_exact(4).all(|p| p[3] == 0);
    let premul = !no_alpha
        && px
            .chunks_exact(4)
            .all(|p| p[0] <= p[3] && p[1] <= p[3] && p[2] <= p[3]);
    for p in px.chunks_exact_mut(4) {
        p.swap(0, 2);
        if no_alpha {
            p[3] = 255;
        } else if premul && p[3] > 0 && p[3] < 255 {
            let a = u32::from(p[3]);
            for c in &mut p[..3] {
                *c = ((u32::from(*c) * 255 + a / 2) / a).min(255) as u8;
            }
        }
    }
    px
}

#[cfg(windows)]
fn encode_png(width: u32, height: u32, rgba: &[u8]) -> Option<Vec<u8>> {
    let mut out = Vec::new();
    let mut enc = png::Encoder::new(&mut out, width, height);
    enc.set_color(png::ColorType::Rgba);
    enc.set_depth(png::BitDepth::Eight);
    let mut w = enc.write_header().ok()?;
    w.write_image_data(rgba).ok()?;
    w.finish().ok()?;
    Some(out)
}

#[cfg(windows)]
pub fn detect_apps(specs: &[AiAppDetectSpec]) -> Vec<AiAppDetectResult> {
    let procs = super::processes::running_processes();
    specs
        .iter()
        .map(|spec| {
            let target = spec.install.iter().find_map(|src| match src {
                InstallSourceSpec::Store { family, app_id } => {
                    if family.is_empty()
                        || app_id.is_empty()
                        || family.contains(['!', '\\', '/'])
                        || app_id.contains(['!', '\\', '/'])
                    {
                        return None;
                    }
                    has_store_package(family)
                        .then(|| ("aumid".to_string(), format!("{family}!{app_id}")))
                }
                InstallSourceSpec::Exe { path } => expand_exe(path)
                    .filter(|p| p.is_file())
                    .map(|p| ("exe".to_string(), p.to_string_lossy().into_owned())),
            });
            let running = procs.iter().any(|p| {
                spec.processes
                    .iter()
                    .any(|name| name.eq_ignore_ascii_case(&p.name))
            });
            let (installed, target_kind, target_value, local_icon) = match target {
                Some((kind, value)) => {
                    let parsing = if kind == "aumid" {
                        format!("shell:AppsFolder\\{value}")
                    } else {
                        value.clone()
                    };
                    let icon = extract_local_icon(&parsing);
                    (true, Some(kind), Some(value), icon)
                }
                None => (false, None, None, None),
            };
            AiAppDetectResult {
                id: spec.id.clone(),
                installed,
                running,
                target_kind,
                target_value,
                local_icon,
            }
        })
        .collect()
}

#[cfg(not(windows))]
pub fn detect_apps(specs: &[AiAppDetectSpec]) -> Vec<AiAppDetectResult> {
    specs
        .iter()
        .map(|spec| AiAppDetectResult {
            id: spec.id.clone(),
            installed: false,
            running: false,
            target_kind: None,
            target_value: None,
            local_icon: None,
        })
        .collect()
}

#[cfg(windows)]
pub fn launch_or_focus(
    processes: &[String],
    target_kind: &str,
    target_value: &str,
) -> Result<String, String> {
    use std::os::windows::process::CommandExt;

    let pids = super::processes::pids_named(processes);
    if !pids.is_empty() && focus_window(&pids) {
        return Ok("focused".to_string());
    }
    let arg = match target_kind {
        "aumid" => format!("shell:AppsFolder\\{target_value}"),
        "exe" => target_value.to_string(),
        other => return Err(format!("Unsupported launch target: {other}")),
    };
    std::process::Command::new("explorer.exe")
        .arg(arg)
        .creation_flags(0x0800_0000)
        .spawn()
        .map(|_| "launched".to_string())
        .map_err(|e| format!("Failed to launch app: {e}"))
}

#[cfg(not(windows))]
pub fn launch_or_focus(
    _processes: &[String],
    _target_kind: &str,
    _target_value: &str,
) -> Result<String, String> {
    Err("Windows only".to_string())
}

#[cfg(windows)]
fn focus_window(pids: &std::collections::HashSet<u32>) -> bool {
    use windows_sys::Win32::Foundation::{HWND, LPARAM};
    use windows_sys::Win32::Graphics::Dwm::{DwmGetWindowAttribute, DWMWA_CLOAKED};
    use windows_sys::Win32::UI::WindowsAndMessaging::{
        EnumWindows, GetWindow, GetWindowLongW, GetWindowThreadProcessId, IsIconic,
        IsWindowVisible, SetForegroundWindow, ShowWindow, GWL_EXSTYLE, GW_OWNER, SW_RESTORE,
    };

    struct Ctx<'a> {
        pids: &'a std::collections::HashSet<u32>,
        found: HWND,
    }

    unsafe extern "system" fn cb(hwnd: HWND, lparam: LPARAM) -> i32 {
        const WS_EX_TOOLWINDOW: u32 = 0x0000_0080;
        const WS_EX_APPWINDOW: u32 = 0x0004_0000;
        let ctx = unsafe { &mut *(lparam as *mut Ctx) };
        unsafe {
            let mut cloaked = 0u32;
            let is_cloaked = DwmGetWindowAttribute(
                hwnd,
                DWMWA_CLOAKED as _,
                &mut cloaked as *mut u32 as *mut core::ffi::c_void,
                std::mem::size_of::<u32>() as u32,
            ) == 0
                && cloaked != 0;
            let visible = IsWindowVisible(hwnd) != 0;
            let owned = !GetWindow(hwnd, GW_OWNER).is_null();
            let ex = GetWindowLongW(hwnd, GWL_EXSTYLE) as u32;
            let tool = ex & WS_EX_TOOLWINDOW != 0 && ex & WS_EX_APPWINDOW == 0;
            if !visible || owned || tool || is_cloaked {
                return 1;
            }
            let mut pid = 0u32;
            GetWindowThreadProcessId(hwnd, &mut pid);
            if ctx.pids.contains(&pid) {
                ctx.found = hwnd;
                return 0;
            }
        }
        1
    }

    let mut ctx = Ctx {
        pids,
        found: std::ptr::null_mut(),
    };
    unsafe {
        EnumWindows(Some(cb), &mut ctx as *mut Ctx as LPARAM);
        if ctx.found.is_null() {
            return false;
        }
        if IsIconic(ctx.found) != 0 {
            ShowWindow(ctx.found, SW_RESTORE);
        }
        SetForegroundWindow(ctx.found);
    }
    true
}

#[cfg(all(test, windows))]
mod tests {
    use super::expand_exe;

    #[test]
    fn expand_exe_supports_userprofile_and_localappdata_opencode_paths() {
        let desktop = expand_exe(r"%LOCALAPPDATA%\Programs\ai.opencode.desktop\OpenCode.exe");
        assert!(desktop.is_some());
        assert!(desktop
            .unwrap()
            .to_string_lossy()
            .ends_with(r"\Programs\ai.opencode.desktop\OpenCode.exe"));

        let cli = expand_exe(r"%USERPROFILE%\.opencode\bin\opencode.exe");
        assert!(cli.is_some());
        assert!(cli
            .unwrap()
            .to_string_lossy()
            .ends_with(r"\.opencode\bin\opencode.exe"));

        assert!(expand_exe(r"%USERPROFILE%\..\evil.exe").is_none());
        assert!(expand_exe(r"%USERPROFILE%\.opencode\bin\opencode.cmd").is_none());
    }
}
