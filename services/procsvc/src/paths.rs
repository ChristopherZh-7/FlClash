//! exe 路径工具：不区分大小写的比较、按 PID 取完整映像路径。

use std::ffi::c_void;
use windows_sys::Win32::Foundation::{CloseHandle, FILETIME, HANDLE};
use windows_sys::Win32::System::Threading::{
    GetProcessTimes, OpenProcess, QueryFullProcessImageNameW, PROCESS_NAME_WIN32,
    PROCESS_QUERY_LIMITED_INFORMATION,
};

use flclash_procsvc_proto::ProcessKind;

use crate::reconcile::exe_key;

/// 两个 exe 路径是否指同一文件（按 [`exe_key`] 比较）。
pub fn same_path(a: &str, b: &str) -> bool {
    exe_key(a) == exe_key(b)
}

/// 规则里的进程 `pattern` 是否命中完整映像路径 `exe`：`kind=Name` 时比较文件名，
/// `kind=Path` 时比较整条路径。与 ProxyBridge 的匹配方式一致。
pub fn matches_process(kind: ProcessKind, pattern: &str, exe: &str) -> bool {
    match kind {
        ProcessKind::Name => {
            let key = exe_key(exe);
            exe_key(pattern) == key.rsplit('\\').next().unwrap_or(&key)
        }
        ProcessKind::Path => same_path(pattern, exe),
    }
}

/// 引擎接口只收到规则里的进程字符串（不带种类）时，按写法判断种类。
/// 服务端校验保证规则的 `kind` 与写法一致（进程名不含路径分隔符或盘符，完整路径必含），
/// 所以结果与规则的 `kind` 相同。
pub fn pattern_kind(pattern: &str) -> ProcessKind {
    if flclash_procsvc_proto::is_process_name(pattern.trim()) {
        ProcessKind::Name
    } else {
        ProcessKind::Path
    }
}

/// 完整映像路径 `exe` 归哪条规则（`rules` 为 (规则 id, 进程写法)）：按完整路径命中的规则优先于
/// 按进程名命中的（与 ProxyBridge 的匹配一致：路径规则更具体），同类里取 id 最小的，结果确定。
pub fn rule_for_exe<'a>(rules: impl IntoIterator<Item = (&'a str, &'a str)>, exe: &str) -> Option<String> {
    rules
        .into_iter()
        .map(|(id, pattern)| (id, pattern_kind(pattern), pattern))
        .filter(|(_, kind, pattern)| matches_process(*kind, pattern, exe))
        .min_by_key(|(id, kind, _)| (*kind != ProcessKind::Path, *id))
        .map(|(id, _, _)| id.to_string())
}

/// 断开 `pattern` 的旧连接时，完整映像路径为 `exe` 的进程是否在内。`pattern` 是进程名时，
/// 完整路径就是 `path_rule_exes`（当前按路径的规则的 exe）之一的进程不在内：它们归那些规则管。
pub fn reset_hits(pattern: &str, path_rule_exes: &[String], exe: &str) -> bool {
    let kind = pattern_kind(pattern);
    matches_process(kind, pattern, exe)
        && (kind == ProcessKind::Path || !path_rule_exes.iter().any(|p| same_path(p, exe)))
}

/// 进程的完整映像路径（Win32 形式）；进程已退出或无权访问时为 None。
pub fn exe_of_pid(pid: u32) -> Option<String> {
    // 长路径上限：最多 32767 个 UTF-16 单元。
    let mut buf = vec![0u16; 32768];
    let mut len = buf.len() as u32;
    // SAFETY: 句柄只在本函数内使用并关闭；buf/len 描述的是一块有效、可写的缓冲区。
    let ok = unsafe {
        let h = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, 0, pid);
        if h.is_null() {
            return None;
        }
        let ok = QueryFullProcessImageNameW(h, PROCESS_NAME_WIN32, buf.as_mut_ptr(), &mut len);
        CloseHandle(h);
        ok
    };
    (ok != 0).then(|| String::from_utf16_lossy(&buf[..len as usize]))
}

#[repr(C)]
struct ProcessBasicInformation {
    exit_status: i32,
    peb_base_address: *mut c_void,
    affinity_mask: usize,
    base_priority: i32,
    unique_process_id: usize,
    inherited_from_unique_process_id: usize,
}

#[repr(C)]
struct UnicodeString {
    length: u16,
    maximum_length: u16,
    buffer: *const u16,
}

#[link(name = "ntdll")]
extern "system" {
    fn NtQueryInformationProcess(
        process_handle: HANDLE,
        process_information_class: u32,
        process_information: *mut c_void,
        process_information_length: u32,
        return_length: *mut u32,
    ) -> i32;
}

fn basename_of(path_or_name: &str) -> &str {
    path_or_name
        .rsplit(['\\', '/'])
        .next()
        .unwrap_or(path_or_name)
        .trim()
}

pub fn is_inheritance_stop_exe(path_or_name: &str) -> bool {
    let base = basename_of(path_or_name).to_ascii_lowercase();
    if base.is_empty() {
        return true;
    }
    matches!(
        base.as_str(),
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
            | "dllhost.exe"
            | "searchhost.exe"
            | "startmenuexperiencehost.exe"
            | "shellexperiencehost.exe"
            | "wmiprvse.exe"
            | "spoolsv.exe"
            | "winlogon.exe"
            | "userinit.exe"
            | "system"
            | "flclash.exe"
            | "flclashcore.exe"
            | "flclash-procsvc.exe"
            | "flclashhelperservice.exe"
    )
}

pub fn is_independent_browser_exe(path_or_name: &str) -> bool {
    let base = basename_of(path_or_name).to_ascii_lowercase();
    matches!(
        base.as_str(),
        "chrome.exe"
            | "msedge.exe"
            | "firefox.exe"
            | "brave.exe"
            | "arc.exe"
            | "opera.exe"
            | "vivaldi.exe"
            | "waterfox.exe"
            | "librewolf.exe"
            | "zen.exe"
            | "chromium.exe"
            | "iexplore.exe"
    )
}

pub fn is_webview_host_exe(path_or_name: &str) -> bool {
    let base = basename_of(path_or_name).to_ascii_lowercase();
    base == "msedgewebview2.exe" || base == "wwahost.exe"
}

pub fn extract_webview_exe_name_from_cmdline(cmdline: &str) -> Option<String> {
    let lower = cmdline.to_ascii_lowercase();
    const FLAG: &str = "--webview-exe-name=";
    let mut offset = 0usize;
    while let Some(pos) = lower[offset..].find(FLAG) {
        let abs = offset + pos;
        let boundary_ok = abs == 0 || matches!(cmdline.as_bytes()[abs - 1], b' ' | b'\t' | b'"');
        if boundary_ok {
            let val_start = abs + FLAG.len();
            let rest = &cmdline[val_start..];
            let raw = if let Some(after_q) = rest.strip_prefix('"') {
                after_q.split('"').next().unwrap_or("")
            } else {
                rest.split([' ', '\t', '"']).next().unwrap_or("")
            };
            let trimmed = raw.trim();
            if trimmed.len() >= 5
                && trimmed.len() < 260
                && !trimmed.contains(['\\', '/', ':', ';', ','])
                && trimmed.to_ascii_lowercase().ends_with(".exe")
            {
                return Some(trimmed.to_string());
            }
            return None;
        }
        offset = abs + FLAG.len();
    }
    None
}

fn filetime_u64(ft: FILETIME) -> u64 {
    ((ft.dwHighDateTime as u64) << 32) | (ft.dwLowDateTime as u64)
}

fn query_proc_meta(pid: u32) -> Option<(u32, u64, String, Option<String>)> {
    if pid == 0 || pid == 4 {
        return None;
    }
    // SAFETY: 所有缓冲区与句柄均在函数内初始化、检查并关闭。
    unsafe {
        let h = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, 0, pid);
        if h.is_null() {
            return None;
        }

        let mut ft_create = std::mem::zeroed::<FILETIME>();
        let mut ft_exit = std::mem::zeroed::<FILETIME>();
        let mut ft_kern = std::mem::zeroed::<FILETIME>();
        let mut ft_user = std::mem::zeroed::<FILETIME>();
        let create_time =
            if GetProcessTimes(h, &mut ft_create, &mut ft_exit, &mut ft_kern, &mut ft_user) != 0 {
                filetime_u64(ft_create)
            } else {
                0
            };

        let mut path_buf = vec![0u16; 1024];
        let mut path_len = path_buf.len() as u32;
        let exe = if QueryFullProcessImageNameW(
            h,
            PROCESS_NAME_WIN32,
            path_buf.as_mut_ptr(),
            &mut path_len,
        ) != 0
        {
            String::from_utf16_lossy(&path_buf[..path_len as usize])
        } else {
            String::new()
        };

        let mut pbi = std::mem::zeroed::<ProcessBasicInformation>();
        let ppid = if NtQueryInformationProcess(
            h,
            0, // ProcessBasicInformation
            (&mut pbi as *mut ProcessBasicInformation).cast(),
            std::mem::size_of::<ProcessBasicInformation>() as u32,
            std::ptr::null_mut(),
        ) == 0
        {
            pbi.inherited_from_unique_process_id as u32
        } else {
            0
        };

        let mut webview_host = None;
        if is_webview_host_exe(&exe) {
            let mut cmd_buf = vec![0u8; 4096];
            let mut ret_len = 0u32;
            if NtQueryInformationProcess(
                h,
                60, // ProcessCommandLineInformation
                cmd_buf.as_mut_ptr().cast(),
                cmd_buf.len() as u32,
                &mut ret_len,
            ) == 0
            {
                let us = &*(cmd_buf.as_ptr().cast::<UnicodeString>());
                if !us.buffer.is_null() && us.length > 0 {
                    let chars = (us.length as usize / 2).min(1800);
                    let slice = std::slice::from_raw_parts(us.buffer, chars);
                    let cmd = String::from_utf16_lossy(slice);
                    webview_host = extract_webview_exe_name_from_cmdline(&cmd);
                }
            }
        }

        CloseHandle(h);
        Some((ppid, create_time, exe, webview_host))
    }
}

/// 沿安全父进程链返回进程 `pid` 的候选宿主 exe（与 ProxyBridgeCore.dll 口径一致）。
pub fn ancestor_exes_of_pid(pid: u32, self_exe: &str) -> Vec<String> {
    if pid == 0
        || pid == 4
        || is_inheritance_stop_exe(self_exe)
        || is_independent_browser_exe(self_exe)
    {
        return Vec::new();
    }

    let is_wv = is_webview_host_exe(self_exe);
    let Some((mut cur_ppid, mut cur_create, _, mut fallback_wv)) = query_proc_meta(pid) else {
        return Vec::new();
    };
    if !is_wv {
        fallback_wv = None;
    }

    let mut visited = vec![pid];
    let mut out: Vec<String> = Vec::new();

    for _ in 0..6 {
        if cur_ppid == 0 || cur_ppid == 4 || visited.contains(&cur_ppid) {
            break;
        }
        visited.push(cur_ppid);
        let Some((next_ppid, parent_create, parent_exe, parent_wv)) = query_proc_meta(cur_ppid) else {
            break;
        };
        if cur_create != 0 && parent_create != 0 && parent_create > cur_create {
            break;
        }
        if is_wv && fallback_wv.is_none() && parent_wv.is_some() {
            fallback_wv = parent_wv;
        }
        if !parent_exe.is_empty() {
            if is_inheritance_stop_exe(&parent_exe) {
                break;
            }
            if !is_webview_host_exe(&parent_exe)
                && !out.iter().any(|x| x.eq_ignore_ascii_case(&parent_exe))
            {
                out.push(parent_exe);
            }
        }
        cur_ppid = next_ppid;
        cur_create = parent_create;
    }

    if is_wv {
        if let Some(host) = fallback_wv {
            if !is_inheritance_stop_exe(&host)
                && !is_independent_browser_exe(&host)
                && !out.iter().any(|x| basename_of(x).eq_ignore_ascii_case(&host))
            {
                out.push(host);
            }
        }
    }

    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn same_path_variants() {
        assert!(same_path(r"C:\测试\Ä.exe", "c:/测试/ä.EXE "));
        assert!(!same_path(r"C:\a\b.exe", r"C:\a\b.exe.bak"));
    }

    #[test]
    fn path_rule_wins_flow_attribution() {
        let canary = r"C:\Canary\chrome.exe";
        let stable = r"C:\Stable\chrome.exe";
        // 不论顺序，Canary 的连接都归按路径的规则 b；其他 chrome.exe 归按进程名的规则 a。
        for rules in [
            vec![("a", "chrome.exe"), ("b", r"c:\canary\CHROME.exe")],
            vec![("b", r"c:\canary\CHROME.exe"), ("a", "chrome.exe")],
        ] {
            assert_eq!(rule_for_exe(rules.clone(), canary).as_deref(), Some("b"));
            assert_eq!(rule_for_exe(rules.clone(), stable).as_deref(), Some("a"));
            assert_eq!(rule_for_exe(rules, r"C:\x\other.exe"), None);
        }
        // 同类多条命中时取 id 最小的。
        assert_eq!(rule_for_exe([("z", "chrome.exe"), ("m", "CHROME.EXE")], stable).as_deref(), Some("m"));
    }

    #[test]
    fn name_reset_skips_programs_owned_by_path_rules() {
        let canary = r"C:\Canary\chrome.exe";
        let stable = r"C:\Stable\chrome.exe";
        let paths = vec![r"c:/canary/CHROME.EXE".to_string()];
        assert!(reset_hits("chrome.exe", &paths, stable));
        assert!(!reset_hits("chrome.exe", &paths, canary));
        assert!(reset_hits("chrome.exe", &[], canary));
        // 按路径的规则自己的断连不受影响。
        assert!(reset_hits(r"C:\Canary\chrome.exe", &paths, canary));
        assert!(!reset_hits(r"C:\Canary\chrome.exe", &paths, stable));
    }

    #[test]
    fn matches_process_by_name_or_path() {
        use ProcessKind::{Name, Path};
        let exe = r"C:\Apps\ChatGPT\ChatGPT.exe";
        assert!(matches_process(Name, "chatgpt.EXE", exe));
        assert!(matches_process(Path, r"c:/apps/chatgpt/chatgpt.exe", exe));
        assert!(!matches_process(Path, r"D:\ChatGPT.exe", exe));
        assert!(!matches_process(Name, "GPT.exe", exe));
        assert!(!matches_process(Name, "ChatGPT", exe));
        // 种类由调用方给出，不从内容推断
        assert!(!matches_process(Path, "chatgpt.exe", exe));
        assert!(!matches_process(Name, r"c:\apps\chatgpt\chatgpt.exe", exe));
    }

    #[test]
    fn pattern_kind_of_engine_string() {
        assert_eq!(pattern_kind("a.exe"), ProcessKind::Name);
        assert_eq!(pattern_kind(r"C:\a\a.exe"), ProcessKind::Path);
    }

    #[test]
    fn exe_of_own_pid() {
        let me = std::env::current_exe().unwrap();
        let got = exe_of_pid(std::process::id()).expect("own image path");
        assert!(same_path(&got, &me.to_string_lossy()), "{got} vs {me:?}");
    }

    #[test]
    fn webview_cmdline_and_stop_boundaries() {
        assert_eq!(
            extract_webview_exe_name_from_cmdline(
                r#""C:\Program Files (x86)\Microsoft\EdgeWebView\msedgewebview2.exe" --embedded-browser-webview=1 --webview-exe-name=WhatsApp.exe --webview-exe-version=2.24"#
            )
            .as_deref(),
            Some("WhatsApp.exe")
        );
        assert_eq!(
            extract_webview_exe_name_from_cmdline(
                r#"msedgewebview2.exe --webview-exe-name="DeepSeek Harness.exe" --type=renderer"#
            )
            .as_deref(),
            Some("DeepSeek Harness.exe")
        );
        assert_eq!(
            extract_webview_exe_name_from_cmdline(
                r#"msedgewebview2.exe --webview-exe-name=..\evil.exe"#
            ),
            None
        );
        assert!(is_inheritance_stop_exe(r"C:\Windows\explorer.exe"));
        assert!(is_inheritance_stop_exe(r"C:\Program Files\FlClash\FlClash.exe"));
        assert!(is_independent_browser_exe(
            r"C:\Program Files\Google\Chrome\Application\chrome.exe"
        ));
        assert!(!is_independent_browser_exe("msedgewebview2.exe"));
        assert!(is_webview_host_exe("msedgewebview2.exe"));
        assert!(ancestor_exes_of_pid(std::process::id(), r"C:\Windows\explorer.exe").is_empty());
        assert!(ancestor_exes_of_pid(std::process::id(), r"C:\Apps\chrome.exe").is_empty());
    }
}
