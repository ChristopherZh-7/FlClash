use serde::Serialize;

#[derive(Serialize, Clone, Debug, PartialEq, Eq)]
#[serde(rename_all = "camelCase")]
pub struct RunningProcessInfo {
    pub pid: u32,
    pub name: String,
    pub exe_path: String,
}

#[cfg(windows)]
pub fn running_processes() -> Vec<RunningProcessInfo> {
    use std::collections::HashSet;
    use std::path::Path;

    let mut seen = HashSet::new();
    let mut out: Vec<RunningProcessInfo> = process_ids()
        .into_iter()
        .filter_map(|pid| Some((pid, image_path(pid)?)))
        .filter(|(_, path)| seen.insert(path.to_lowercase()))
        .map(|(pid, exe_path)| RunningProcessInfo {
            pid,
            name: Path::new(&exe_path)
                .file_name()
                .map(|n| n.to_string_lossy().into_owned())
                .unwrap_or_default(),
            exe_path,
        })
        .collect();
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

    process_ids()
        .into_iter()
        .filter(|pid| {
            image_path(*pid)
                .and_then(|p| Path::new(&p).file_name().map(|n| n.to_string_lossy().into_owned()))
                .is_some_and(|n| names.iter().any(|x| x.eq_ignore_ascii_case(&n)))
        })
        .collect()
}

#[cfg(windows)]
fn process_ids() -> Vec<u32> {
    use windows_sys::Win32::Foundation::{CloseHandle, INVALID_HANDLE_VALUE};
    use windows_sys::Win32::System::Diagnostics::ToolHelp::{
        CreateToolhelp32Snapshot, Process32FirstW, Process32NextW, PROCESSENTRY32W,
        TH32CS_SNAPPROCESS,
    };

    let mut pids = Vec::new();
    unsafe {
        let snap = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
        if snap == INVALID_HANDLE_VALUE {
            return pids;
        }
        let mut entry: PROCESSENTRY32W = std::mem::zeroed();
        entry.dwSize = std::mem::size_of::<PROCESSENTRY32W>() as u32;
        let mut ok = Process32FirstW(snap, &mut entry);
        while ok != 0 {
            pids.push(entry.th32ProcessID);
            ok = Process32NextW(snap, &mut entry);
        }
        CloseHandle(snap);
    }
    pids
}

#[cfg(windows)]
fn image_path(pid: u32) -> Option<String> {
    use windows_sys::Win32::Foundation::CloseHandle;
    use windows_sys::Win32::System::Threading::{
        OpenProcess, QueryFullProcessImageNameW, PROCESS_NAME_WIN32,
        PROCESS_QUERY_LIMITED_INFORMATION,
    };

    unsafe {
        let h = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, 0, pid);
        if h.is_null() {
            return None;
        }
        let mut buf = [0u16; 32768];
        let mut len = buf.len() as u32;
        let ok = QueryFullProcessImageNameW(h, PROCESS_NAME_WIN32, buf.as_mut_ptr(), &mut len);
        CloseHandle(h);
        (ok != 0).then(|| String::from_utf16_lossy(&buf[..len as usize]))
    }
}
