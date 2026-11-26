use crate::procroute::{aiapps, client, elevate, processes, store};
use flclash_procsvc_proto::DesiredState;

pub fn procroute_list_processes() -> Result<String, String> {
    let list = processes::running_processes();
    serde_json::to_string(&list).map_err(|e| e.to_string())
}

pub fn procroute_detect_ai_apps(specs_json: String) -> Result<String, String> {
    let specs: Vec<aiapps::AiAppDetectSpec> =
        serde_json::from_str(&specs_json).map_err(|e| format!("Invalid detect specs: {e}"))?;
    let results = aiapps::detect_apps(&specs);
    serde_json::to_string(&results).map_err(|e| e.to_string())
}

pub fn procroute_launch_ai_app(
    processes: Vec<String>,
    target_kind: String,
    target_value: String,
) -> Result<String, String> {
    aiapps::launch_or_focus(&processes, &target_kind, &target_value)
}

pub fn procroute_poll_store_events() -> Result<String, String> {
    let events = store::poll_events();
    serde_json::to_string(&events).map_err(|e| e.to_string())
}

pub async fn procroute_sync(
    desired_json: String,
    retry: bool,
    fetch_flows: bool,
) -> Result<String, String> {
    let desired: DesiredState =
        serde_json::from_str(&desired_json).map_err(|e| format!("Invalid desired state: {e}"))?;
    let snap = client::sync(desired, retry, fetch_flows).await;
    serde_json::to_string(&snap).map_err(|e| e.to_string())
}

pub async fn procroute_goodbye() -> bool {
    client::goodbye().await
}

pub async fn procroute_cleanup_filters() -> Result<(), String> {
    client::cleanup().await
}

pub async fn procroute_service_command(action: String) -> Result<(), String> {
    client::pause_for_maintenance().await;
    elevate::run_service_command(&action).await
}
