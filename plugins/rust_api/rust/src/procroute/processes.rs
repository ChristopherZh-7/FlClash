use serde::Serialize;

#[derive(Serialize, Clone, Debug, PartialEq, Eq)]
#[serde(rename_all = "camelCase")]
pub struct RunningProcessInfo {
    pub pid: u32,
    pub name: String,
    pub exe_path: String,
}

#[cfg(windows)]
#[derive(Clone, Debug)]
pub(crate) struct ProcessTreeNode {
    pub pid: u32,
    pub parent_pid: u32,
    pub name: String,
    pub exe_path: String,
}

#[cfg(windows)]
pub(crate) fn running_process_tree() -> Vec<ProcessTreeNode> {
    use std::path::Path;

    let mut path_buf = vec![0u16; 1024];
    let mut out = Vec::new();
    for (pid, parent_pid, toolhelp_name) in process_entries() {
        let exe_path = image_path_with_buf(pid, &mut path_buf).unwrap_or_default();
        let name = if !exe_path.is_empty() {
            Path::new(&exe_path)
                .file_name()
                .map(|n| n.to_string_lossy().into_owned())
                .filter(|n| !n.is_empty())
                .unwrap_or(toolhelp_name)
        } else {
            toolhelp_name
        };
        if !name.is_empty() {
            out.push(ProcessTreeNode {
                pid,
                parent_pid,
                name,
                exe_path,
            });
        }
    }
    out
}

#[cfg(windows)]
pub fn running_processes() -> Vec<RunningProcessInfo> {
    use std::collections::HashMap;
    use std::path::Path;

    // Prefer entries with a resolved full executable path; fall back to the
    // Toolhelp image name for elevated/protected .exe processes so users can
    // still select them in By Name mode.
    let mut by_path: HashMap<String, RunningProcessInfo> = HashMap::new();
    let mut pathless_by_name: HashMap<String, RunningProcessInfo> = HashMap::new();
    let mut resolved_names: std::collections::HashSet<String> = std::collections::HashSet::new();
    let mut path_buf = vec![0u16; 1024];

    for (pid, _ppid, toolhelp_name) in process_entries() {
        if let Some(exe_path) = image_path_with_buf(pid, &mut path_buf) {
            let key = exe_path.to_lowercase();
            let name = Path::new(&exe_path)
                .file_name()
                .map(|n| n.to_string_lossy().into_owned())
                .filter(|n| !n.is_empty())
                .unwrap_or(toolhelp_name);
            if !name.is_empty() {
                resolved_names.insert(name.to_lowercase());
                by_path.entry(key).or_insert(RunningProcessInfo {
                    pid,
                    name,
                    exe_path,
                });
            }
        } else if toolhelp_name.to_ascii_lowercase().ends_with(".exe") {
            let name_key = toolhelp_name.to_lowercase();
            pathless_by_name
                .entry(name_key)
                .or_insert(RunningProcessInfo {
                    pid,
                    name: toolhelp_name,
                    exe_path: String::new(),
                });
        }
    }

    let mut out: Vec<RunningProcessInfo> = by_path.into_values().collect();
    for (name_key, info) in pathless_by_name {
        if !resolved_names.contains(&name_key) {
            out.push(info);
        }
    }
    out.sort_by_key(|p| (p.name.to_lowercase(), p.exe_path.to_lowercase()));
    out
}

#[cfg(not(windows))]
pub fn running_processes() -> Vec<RunningProcessInfo> {
    Vec::new()
}

#[cfg(windows)]
pub fn pids_named(names: &[String]) -> std::collections::HashSet<u32> {
    use std::path::Path;

    let mut path_buf = vec![0u16; 1024];
    process_entries()
        .into_iter()
        .filter(|(pid, _ppid, toolhelp_name)| {
            if names.iter().any(|x| x.eq_ignore_ascii_case(toolhelp_name)) {
                return true;
            }
            image_path_with_buf(*pid, &mut path_buf)
                .and_then(|p| Path::new(&p).file_name().map(|n| n.to_string_lossy().into_owned()))
                .is_some_and(|n| names.iter().any(|x| x.eq_ignore_ascii_case(&n)))
        })
        .map(|(pid, _, _)| pid)
        .collect()
}

#[cfg(windows)]
fn process_entries() -> Vec<(u32, u32, String)> {
    use windows_sys::Win32::Foundation::{CloseHandle, INVALID_HANDLE_VALUE};
    use windows_sys::Win32::System::Diagnostics::ToolHelp::{
        CreateToolhelp32Snapshot, Process32FirstW, Process32NextW, PROCESSENTRY32W,
        TH32CS_SNAPPROCESS,
    };

    let mut entries = Vec::new();
    unsafe {
        let snap = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
        if snap == INVALID_HANDLE_VALUE {
            return entries;
        }
        let mut entry: PROCESSENTRY32W = std::mem::zeroed();
        entry.dwSize = std::mem::size_of::<PROCESSENTRY32W>() as u32;
        let mut ok = Process32FirstW(snap, &mut entry);
        while ok != 0 {
            let end = entry
                .szExeFile
                .iter()
                .position(|&c| c == 0)
                .unwrap_or(entry.szExeFile.len());
            let name = String::from_utf16_lossy(&entry.szExeFile[..end]);
            entries.push((entry.th32ProcessID, entry.th32ParentProcessID, name));
            ok = Process32NextW(snap, &mut entry);
        }
        CloseHandle(snap);
    }
    entries
}

#[cfg(windows)]
fn image_path_with_buf(pid: u32, buf: &mut Vec<u16>) -> Option<String> {
    use windows_sys::Win32::Foundation::{
        CloseHandle, GetLastError, ERROR_INSUFFICIENT_BUFFER,
    };
    use windows_sys::Win32::System::Threading::{
        OpenProcess, QueryFullProcessImageNameW, PROCESS_NAME_WIN32,
        PROCESS_QUERY_LIMITED_INFORMATION,
    };

    if pid == 0 {
        return None;
    }

    unsafe {
        let h = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, 0, pid);
        if h.is_null() {
            return None;
        }
        let mut result = None;
        loop {
            let mut len = buf.len() as u32;
            let ok = QueryFullProcessImageNameW(h, PROCESS_NAME_WIN32, buf.as_mut_ptr(), &mut len);
            if ok != 0 {
                result = Some(String::from_utf16_lossy(&buf[..len as usize]));
                break;
            }
            if GetLastError() == ERROR_INSUFFICIENT_BUFFER && buf.len() < 32768 {
                let next_len = (buf.len() * 2).min(32768);
                buf.resize(next_len, 0);
                continue;
            }
            break;
        }
        CloseHandle(h);
        result
    }
}
