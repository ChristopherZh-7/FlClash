use flclash_procsvc_proto::{DesiredState, Flow, LearnedPath, SvcStatus};
use serde::Serialize;
use std::collections::HashMap;

#[derive(Serialize, Clone, Debug)]
#[serde(rename_all = "camelCase")]
pub struct RuleRate {
    pub up_bps: u64,
    pub down_bps: u64,
}

#[derive(Serialize, Clone, Debug)]
#[serde(rename_all = "camelCase")]
pub struct SyncSnapshot {
    pub component: String,
    pub component_error: Option<String>,
    pub confirmed: bool,
    pub apply_errors: Vec<String>,
    pub status: Option<SvcStatus>,
    pub flows: Vec<Flow>,
    pub rule_rates: HashMap<String, RuleRate>,
    pub learned: Vec<LearnedPath>,
}

#[cfg(windows)]
mod imp {
    use super::{RuleRate, SyncSnapshot};
    use flclash_procsvc_proto::{
        decode, decode_len, encode, DesiredState, Flow, Request, Response, SvcStatus, PIPE_NAME,
        PROTO_VERSION, SERVICE_NAME,
    };
    use std::collections::HashMap;
    use std::io;
    use std::os::windows::io::AsRawHandle;
    use std::sync::OnceLock;
    use std::time::{Duration, Instant};
    use tokio::io::{AsyncReadExt, AsyncWriteExt};
    use tokio::net::windows::named_pipe::{ClientOptions, NamedPipeClient};
    use tokio::sync::Mutex;
    use tokio::time::timeout;
    use windows_sys::Win32::Foundation::{
        ERROR_ACCESS_DENIED, ERROR_FILE_NOT_FOUND, ERROR_PIPE_BUSY, ERROR_SERVICE_ALREADY_RUNNING,
        ERROR_SERVICE_DOES_NOT_EXIST,
    };
    use windows_sys::Win32::System::Pipes::GetNamedPipeServerProcessId;
    use windows_sys::Win32::System::Services::{
        CloseServiceHandle, OpenSCManagerW, OpenServiceW, QueryServiceStatusEx, StartServiceW,
        SC_HANDLE, SC_MANAGER_CONNECT, SC_STATUS_PROCESS_INFO, SERVICE_QUERY_STATUS,
        SERVICE_RUNNING, SERVICE_START, SERVICE_STATUS_PROCESS,
    };

    const CALL_TIMEOUT: Duration = Duration::from_secs(5);
    type FlowKey = (u32, String, u16, bool);

    struct ScHandle(SC_HANDLE);
    impl Drop for ScHandle {
        fn drop(&mut self) {
            unsafe { CloseServiceHandle(self.0) };
        }
    }

    fn open_service(access: u32) -> Result<Option<ScHandle>, String> {
        let name: Vec<u16> = SERVICE_NAME.encode_utf16().chain(Some(0)).collect();
        unsafe {
            let scm = OpenSCManagerW(std::ptr::null(), std::ptr::null(), SC_MANAGER_CONNECT);
            if scm.is_null() {
                return Err(format!("OpenSCManagerW failed: {}", io::Error::last_os_error()));
            }
            let scm = ScHandle(scm);
            let svc = OpenServiceW(scm.0, name.as_ptr(), access);
            if svc.is_null() {
                let e = io::Error::last_os_error();
                if e.raw_os_error() == Some(ERROR_SERVICE_DOES_NOT_EXIST as i32) {
                    return Ok(None);
                }
                return Err(format!("OpenServiceW failed: {e}"));
            }
            Ok(Some(ScHandle(svc)))
        }
    }

    fn query_service() -> Result<Option<SERVICE_STATUS_PROCESS>, String> {
        let Some(svc) = open_service(SERVICE_QUERY_STATUS)? else {
            return Ok(None);
        };
        unsafe {
            let mut status: SERVICE_STATUS_PROCESS = std::mem::zeroed();
            let mut needed = 0u32;
            let ok = QueryServiceStatusEx(
                svc.0,
                SC_STATUS_PROCESS_INFO,
                &mut status as *mut _ as *mut u8,
                std::mem::size_of::<SERVICE_STATUS_PROCESS>() as u32,
                &mut needed,
            );
            if ok == 0 {
                return Err(format!(
                    "QueryServiceStatusEx failed: {}",
                    io::Error::last_os_error()
                ));
            }
            Ok(Some(status))
        }
    }

    fn start_service() -> Result<(), String> {
        let Some(svc) = open_service(SERVICE_START)? else {
            return Err("Process routing service not installed".into());
        };
        let ok = unsafe { StartServiceW(svc.0, 0, std::ptr::null()) };
        let e = io::Error::last_os_error();
        if ok == 0 && e.raw_os_error() != Some(ERROR_SERVICE_ALREADY_RUNNING as i32) {
            return Err(format!("StartServiceW failed: {e}"));
        }
        Ok(())
    }

    fn verify_server(pipe: &NamedPipeClient) -> Result<(), (String, Option<String>)> {
        let mut server_pid = 0u32;
        let ok = unsafe { GetNamedPipeServerProcessId(pipe.as_raw_handle(), &mut server_pid) };
        let service_pid = query_service().ok().flatten().map(|s| s.dwProcessId);
        if ok == 0 || server_pid == 0 || service_pid != Some(server_pid) {
            return Err((
                "error".into(),
                Some("Pipe server identity verification failed".into()),
            ));
        }
        Ok(())
    }

    fn open_pipe() -> Result<NamedPipeClient, (String, Option<String>)> {
        match ClientOptions::new().open(PIPE_NAME) {
            Ok(pipe) => {
                verify_server(&pipe)?;
                Ok(pipe)
            }
            Err(e) => Err(match e.raw_os_error().map(|c| c as u32) {
                Some(ERROR_FILE_NOT_FOUND) => match query_service() {
                    Ok(None) => ("notInstalled".into(), None),
                    Ok(Some(s)) if s.dwCurrentState == SERVICE_RUNNING => {
                        ("error".into(), Some("Service running but pipe unreachable".into()))
                    }
                    Ok(Some(_)) => ("stopped".into(), None),
                    Err(msg) => ("error".into(), Some(msg)),
                },
                Some(ERROR_ACCESS_DENIED) => ("ownedByOtherUser".into(), None),
                Some(ERROR_PIPE_BUSY) => ("error".into(), Some("Service pipe busy".into())),
                _ => ("error".into(), Some(format!("Pipe open failed: {e}"))),
            }),
        }
    }

    async fn exchange(pipe: &mut NamedPipeClient, req: &Request) -> Result<Response, String> {
        timeout(CALL_TIMEOUT, async {
            let io_err = |e: io::Error| format!("Pipe IO failed: {e}");
            pipe.write_all(&encode(req)?).await.map_err(io_err)?;
            let mut header = [0u8; 4];
            pipe.read_exact(&mut header).await.map_err(io_err)?;
            let mut body = vec![0u8; decode_len(header)?];
            pipe.read_exact(&mut body).await.map_err(io_err)?;
            decode(&body)
        })
        .await
        .unwrap_or_else(|_| Err("Service request timed out".into()))
    }

    fn rule_of_spec(spec_id: &str) -> &str {
        spec_id.rsplit_once('#').map_or(spec_id, |(base, _)| base)
    }

    #[derive(Default)]
    struct SessionState {
        pipe: Option<NamedPipeClient>,
        registered: bool,
        start_tried: bool,
        attempted: Option<DesiredState>,
        last_sent: Option<DesiredState>,
        apply_errors: Vec<String>,
        prev_flows: Option<(Instant, HashMap<FlowKey, (u64, u64)>)>,
        last_rates: HashMap<String, RuleRate>,
        last_flows: Vec<Flow>,
        last_status: Option<SvcStatus>,
    }

    impl SessionState {
        fn disconnect(&mut self) {
            self.pipe = None;
            self.registered = false;
            self.prev_flows = None;
            self.last_rates.clear();
            self.last_flows.clear();
            self.last_status = None;
        }

        fn update_rates(&mut self, flows: &[Flow]) -> HashMap<String, RuleRate> {
            let now = Instant::now();
            let mut cur: HashMap<FlowKey, (u64, u64)> = HashMap::new();
            let mut rule_of: HashMap<FlowKey, &str> = HashMap::new();
            for f in flows {
                let Some(rule) = f.rule_id.as_deref() else {
                    continue;
                };
                let key = (f.pid, f.host.clone(), f.port, f.udp);
                let e = cur.entry(key.clone()).or_default();
                e.0 += f.sent;
                e.1 += f.received;
                rule_of.insert(key, rule);
            }
            let mut rates = HashMap::new();
            if let Some((then, prev)) = &self.prev_flows {
                let secs = now.saturating_duration_since(*then).as_secs_f64().max(0.001);
                let mut bytes: HashMap<&str, (u64, u64)> = HashMap::new();
                for (key, (sent, recv)) in &cur {
                    let (ps, pr) = prev.get(key).copied().unwrap_or_default();
                    let e = bytes.entry(rule_of[key]).or_default();
                    e.0 += sent.saturating_sub(ps);
                    e.1 += recv.saturating_sub(pr);
                }
                for (rule, (up, down)) in bytes {
                    rates.insert(
                        rule.to_string(),
                        RuleRate {
                            up_bps: (up as f64 / secs).round() as u64,
                            down_bps: (down as f64 / secs).round() as u64,
                        },
                    );
                }
            }
            self.prev_flows = Some((now, cur));
            rates
        }

        async fn ensure_connected(&mut self) -> Result<(), (String, Option<String>)> {
            if self.pipe.is_some() {
                return Ok(());
            }
            let opened = match open_pipe() {
                Ok(p) => Ok(p),
                Err((ref state, _)) if state == "stopped" && !self.start_tried => {
                    self.start_tried = true;
                    let _ = start_service();
                    tokio::time::sleep(Duration::from_millis(350)).await;
                    open_pipe()
                }
                Err(e) => Err(e),
            };
            let mut pipe = opened?;
            match exchange(&mut pipe, &Request::Hello { version: PROTO_VERSION }).await {
                Ok(Response::Hello { accepted: true, .. }) => {
                    self.start_tried = false;
                    self.pipe = Some(pipe);
                    self.registered = false;
                    if self.apply_errors.is_empty() {
                        self.attempted = None;
                        self.last_sent = None;
                    }
                    Ok(())
                }
                Ok(Response::Hello { accepted: false, .. }) => Err(("needsUpdate".into(), None)),
                Ok(other) => Err(("error".into(), Some(format!("Unexpected Hello reply: {other:?}")))),
                Err(e) => Err(("error".into(), Some(e))),
            }
        }
    }

    static SESSION: OnceLock<Mutex<SessionState>> = OnceLock::new();

    fn session() -> &'static Mutex<SessionState> {
        SESSION.get_or_init(|| Mutex::new(SessionState::default()))
    }

    pub async fn sync(mut desired: DesiredState, retry: bool, fetch_flows: bool) -> SyncSnapshot {
        desired.routa_pid = std::process::id();
        let mut st = session().lock().await;
        if let Err((component, component_error)) = st.ensure_connected().await {
            st.disconnect();
            return SyncSnapshot {
                component,
                component_error,
                confirmed: false,
                apply_errors: st.apply_errors.clone(),
                status: None,
                flows: Vec::new(),
                rule_rates: HashMap::new(),
                learned: Vec::new(),
            };
        }

        if !st.registered {
            let pid = desired.routa_pid;
            let res = exchange(st.pipe.as_mut().unwrap(), &Request::Attach { routa_pid: pid }).await;
            match res {
                Ok(Response::Ok) => st.registered = true,
                other => {
                    st.disconnect();
                    return SyncSnapshot {
                        component: "error".into(),
                        component_error: Some(format!("Attach failed: {other:?}")),
                        confirmed: false,
                        apply_errors: st.apply_errors.clone(),
                        status: None,
                        flows: Vec::new(),
                        rule_rates: HashMap::new(),
                        learned: Vec::new(),
                    };
                }
            }
        }

        let need_push = retry || st.attempted.as_ref() != Some(&desired);
        if need_push {
            st.attempted = Some(desired.clone());
            let req = if retry {
                Request::RetryApply(desired.clone())
            } else {
                Request::Apply(desired.clone())
            };
            match exchange(st.pipe.as_mut().unwrap(), &req).await {
                Ok(Response::Ok) => {
                    st.apply_errors.clear();
                    st.last_sent = Some(desired.clone());
                }
                Ok(Response::Applied { errors }) => {
                    st.apply_errors = errors;
                    st.last_sent = Some(desired.clone());
                }
                Ok(Response::Error(msg)) => {
                    st.apply_errors = vec![msg];
                    st.last_sent = None;
                }
                Ok(other) => {
                    st.last_sent = None;
                    st.apply_errors = vec![format!("Unexpected Apply reply: {other:?}")];
                }
                Err(e) => {
                    st.last_sent = None;
                    st.apply_errors = vec![e.clone()];
                    st.disconnect();
                    return SyncSnapshot {
                        component: "error".into(),
                        component_error: Some(e),
                        confirmed: false,
                        apply_errors: st.apply_errors.clone(),
                        status: None,
                        flows: Vec::new(),
                        rule_rates: HashMap::new(),
                        learned: Vec::new(),
                    };
                }
            }
        }

        if fetch_flows {
            match exchange(st.pipe.as_mut().unwrap(), &Request::GetFlows).await {
                Ok(Response::Flows(mut flows)) => {
                    for f in &mut flows {
                        if let Some(id) = &mut f.rule_id {
                            *id = rule_of_spec(id).to_string();
                        }
                    }
                    st.last_rates = st.update_rates(&flows);
                    st.last_flows = flows;
                }
                Err(e) => {
                    st.disconnect();
                    return SyncSnapshot {
                        component: "error".into(),
                        component_error: Some(e),
                        confirmed: false,
                        apply_errors: st.apply_errors.clone(),
                        status: None,
                        flows: Vec::new(),
                        rule_rates: HashMap::new(),
                        learned: Vec::new(),
                    };
                }
                Ok(_) => {}
            }
        }

        if fetch_flows || need_push || st.last_status.is_none() {
            match exchange(st.pipe.as_mut().unwrap(), &Request::GetStatus).await {
                Ok(Response::Status(status)) => st.last_status = Some(status),
                Err(e) => {
                    st.disconnect();
                    return SyncSnapshot {
                        component: "error".into(),
                        component_error: Some(e),
                        confirmed: false,
                        apply_errors: st.apply_errors.clone(),
                        status: None,
                        flows: Vec::new(),
                        rule_rates: HashMap::new(),
                        learned: Vec::new(),
                    };
                }
                Ok(_) => {}
            }
        }

        let confirmed = st.last_sent.as_ref() == Some(&desired);
        let learned = st
            .last_status
            .as_ref()
            .map(|s| s.learned.clone())
            .unwrap_or_default();
        SyncSnapshot {
            component: "running".into(),
            component_error: None,
            confirmed,
            apply_errors: st.apply_errors.clone(),
            status: st.last_status.clone(),
            flows: st.last_flows.clone(),
            rule_rates: st.last_rates.clone(),
            learned,
        }
    }

    pub async fn goodbye() -> bool {
        let mut st = session().lock().await;
        let registered = st.registered;
        let ok = if let Some(pipe) = st.pipe.as_mut() {
            matches!(exchange(pipe, &Request::Goodbye).await, Ok(Response::Ok)) && registered
        } else {
            false
        };
        st.disconnect();
        ok
    }

    pub async fn cleanup() -> Result<(), String> {
        let mut st = session().lock().await;
        if let Some(pipe) = st.pipe.as_mut() {
            match exchange(pipe, &Request::CleanupFilters).await {
                Ok(Response::Ok) => return Ok(()),
                Ok(Response::Applied { errors }) => return Err(errors.join("; ")),
                Ok(Response::Error(e)) => return Err(e),
                Ok(other) => return Err(format!("Unexpected CleanupFilters reply: {other:?}")),
                Err(e) => {
                    st.disconnect();
                    return Err(e);
                }
            }
        }
        Err("Process routing service is not connected".into())
    }

    pub async fn pause_for_maintenance() {
        let mut st = session().lock().await;
        st.disconnect();
        st.attempted = None;
        st.last_sent = None;
        st.start_tried = false;
    }
}

#[cfg(windows)]
pub async fn sync(desired: DesiredState, retry: bool, fetch_flows: bool) -> SyncSnapshot {
    imp::sync(desired, retry, fetch_flows).await
}

#[cfg(windows)]
pub async fn goodbye() -> bool {
    imp::goodbye().await
}

#[cfg(windows)]
pub async fn cleanup() -> Result<(), String> {
    imp::cleanup().await
}

#[cfg(windows)]
pub async fn pause_for_maintenance() {
    imp::pause_for_maintenance().await
}

#[cfg(not(windows))]
pub async fn sync(_desired: DesiredState, _retry: bool, _fetch_flows: bool) -> SyncSnapshot {
    SyncSnapshot {
        component: "unsupported".into(),
        component_error: None,
        confirmed: false,
        apply_errors: Vec::new(),
        status: None,
        flows: Vec::new(),
        rule_rates: HashMap::new(),
        learned: Vec::new(),
    }
}

#[cfg(not(windows))]
pub async fn goodbye() -> bool {
    false
}

#[cfg(not(windows))]
pub async fn cleanup() -> Result<(), String> {
    Err("Windows only".into())
}

#[cfg(not(windows))]
pub async fn pause_for_maintenance() {}
