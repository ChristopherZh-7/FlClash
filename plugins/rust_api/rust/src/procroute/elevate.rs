#[cfg(windows)]
pub async fn run_service_command(cmd: &str) -> Result<(), String> {
    use std::io;
    use std::iter::repeat_n;
    use std::os::windows::ffi::OsStrExt;
    use std::path::{Path, PathBuf};
    use windows_sys::Win32::Foundation::{CloseHandle, LocalFree, ERROR_CANCELLED, HANDLE};
    use windows_sys::Win32::Security::Authorization::ConvertSidToStringSidW;
    use windows_sys::Win32::Security::{GetTokenInformation, TokenUser, TOKEN_QUERY, TOKEN_USER};
    use windows_sys::Win32::System::Threading::{
        GetCurrentProcess, GetExitCodeProcess, OpenProcessToken, WaitForSingleObject, INFINITE,
    };
    use windows_sys::Win32::UI::Shell::{
        ShellExecuteExW, SEE_MASK_NOASYNC, SEE_MASK_NOCLOSEPROCESS, SHELLEXECUTEINFOW,
    };
    use windows_sys::Win32::UI::WindowsAndMessaging::SW_HIDE;

    const HELPER: &str = "flclash-procsvc.exe";
    const SOURCE_DIR: &str = "procsvc";

    fn wide(s: &std::ffi::OsStr) -> Vec<u16> {
        s.encode_wide().chain(Some(0)).collect()
    }

    fn quote(arg: &str) -> String {
        if !arg.is_empty() && !arg.contains([' ', '\t', '\n', '\x0b', '"']) {
            return arg.to_string();
        }
        let mut out = String::from('"');
        let mut backslashes = 0;
        for c in arg.chars() {
            if c == '\\' {
                backslashes += 1;
                continue;
            }
            let n = if c == '"' { backslashes * 2 + 1 } else { backslashes };
            out.extend(repeat_n('\\', n));
            out.push(c);
            backslashes = 0;
        }
        out.extend(repeat_n('\\', backslashes * 2));
        out.push('"');
        out
    }

    fn current_user_sid() -> Result<String, String> {
        unsafe {
            let mut token: HANDLE = std::ptr::null_mut();
            if OpenProcessToken(GetCurrentProcess(), TOKEN_QUERY, &mut token) == 0 {
                return Err(format!("OpenProcessToken failed: {}", io::Error::last_os_error()));
            }
            let mut len = 0u32;
            GetTokenInformation(token, TokenUser, std::ptr::null_mut(), 0, &mut len);
            let mut buf = vec![0u64; (len as usize).div_ceil(8)];
            let ok = GetTokenInformation(token, TokenUser, buf.as_mut_ptr().cast(), len, &mut len);
            CloseHandle(token);
            if ok == 0 {
                return Err(format!("GetTokenInformation failed: {}", io::Error::last_os_error()));
            }
            let user = &*(buf.as_ptr() as *const TOKEN_USER);
            let mut s: *mut u16 = std::ptr::null_mut();
            if ConvertSidToStringSidW(user.User.Sid, &mut s) == 0 {
                return Err(format!(
                    "ConvertSidToStringSidW failed: {}",
                    io::Error::last_os_error()
                ));
            }
            let n = (0..).take_while(|&i| *s.add(i) != 0).count();
            let sid = String::from_utf16_lossy(std::slice::from_raw_parts(s, n));
            LocalFree(s.cast());
            Ok(sid)
        }
    }

    fn locate_helper(exe_dir: Option<&Path>) -> Result<PathBuf, String> {
        if let Some(p) = exe_dir.map(|d| d.join(HELPER)).filter(|p| p.is_file()) {
            return Ok(p);
        }
        Err(format!("Process routing service not found: {HELPER}"))
    }

    fn locate_source(exe_dir: Option<&Path>) -> Result<PathBuf, String> {
        exe_dir
            .map(|d| d.join(SOURCE_DIR))
            .filter(|p| p.is_dir())
            .ok_or_else(|| format!("Process routing runtime directory not found: {SOURCE_DIR}"))
    }

    let exe_dir = std::env::current_exe()
        .ok()
        .and_then(|e| e.parent().map(Path::to_path_buf));
    let helper = locate_helper(exe_dir.as_deref())?;
    let mut args = match cmd {
        "install" => {
            let source = locate_source(exe_dir.as_deref())?;
            vec![
                "--install".into(),
                "--owner-sid".into(),
                current_user_sid()?,
                "--source".into(),
                source.to_string_lossy().into_owned(),
            ]
        }
        "uninstall" => vec!["--uninstall".into()],
        "cleanup" => vec!["--cleanup".into()],
        other => return Err(format!("Unknown service command: {other}")),
    };

    let mut rand_buf = [0u8; 12];
    if getrandom::fill(&mut rand_buf).is_err() {
        rand_buf[..4].copy_from_slice(&std::process::id().to_le_bytes());
    }
    let suffix: String = rand_buf.iter().map(|b| format!("{b:02x}")).collect();
    let error_file = std::env::temp_dir().join(format!("flclash-procsvc-error-{suffix}.txt"));
    args.push("--error-file".into());
    args.push(error_file.to_string_lossy().into_owned());
    let params = args.iter().map(|a| quote(a)).collect::<Vec<_>>().join(" ");

    let code = tokio::task::spawn_blocking(move || -> Result<u32, String> {
        let verb = wide("runas".as_ref());
        let file = wide(helper.as_os_str());
        let params = wide(params.as_ref());
        unsafe {
            let mut info: SHELLEXECUTEINFOW = std::mem::zeroed();
            info.cbSize = std::mem::size_of::<SHELLEXECUTEINFOW>() as u32;
            info.fMask = SEE_MASK_NOCLOSEPROCESS | SEE_MASK_NOASYNC;
            info.lpVerb = verb.as_ptr();
            info.lpFile = file.as_ptr();
            info.lpParameters = params.as_ptr();
            info.nShow = SW_HIDE;
            if ShellExecuteExW(&mut info) == 0 {
                let e = io::Error::last_os_error();
                if e.raw_os_error() == Some(ERROR_CANCELLED as i32) {
                    return Err("cancelled".into());
                }
                return Err(format!("ShellExecuteExW failed: {e}"));
            }
            let process: HANDLE = info.hProcess;
            if process.is_null() {
                return Err("Missing elevated process handle".into());
            }
            WaitForSingleObject(process, INFINITE);
            let mut exit_code = 0u32;
            let ok = GetExitCodeProcess(process, &mut exit_code);
            CloseHandle(process);
            if ok == 0 {
                return Err(format!(
                    "GetExitCodeProcess failed: {}",
                    io::Error::last_os_error()
                ));
            }
            Ok(exit_code)
        }
    })
    .await
    .map_err(|e| format!("Service command task failed: {e}"))??;

    let detail = std::fs::read_to_string(&error_file)
        .ok()
        .map(|s| s.trim().to_string())
        .filter(|s| !s.is_empty());
    let _ = std::fs::remove_file(&error_file);
    if code == 0 {
        return Ok(());
    }
    Err(match detail {
        Some(d) => d,
        None => format!("Service command failed with exit code {code}"),
    })
}

#[cfg(not(windows))]
pub async fn run_service_command(_cmd: &str) -> Result<(), String> {
    Err("Windows only".into())
}
