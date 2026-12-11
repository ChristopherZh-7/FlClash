use crate::procroute::{aiapps, client, elevate, installed_apps, processes, store};
use flclash_procsvc_proto::DesiredState;
use serde::Deserialize;

#[derive(Deserialize)]
#[serde(tag = "op", rename_all = "snake_case")]
enum AppCommand {
    ScanInstalledApps,
    ResolveAppExecutables {
        exe_path: String,
    },
    ExtractIcons {
        targets: Vec<installed_apps::IconExtractTarget>,
    },
}

pub fn procroute_list_processes() -> Result<String, String> {
    let list = processes::running_processes();
    serde_json::to_string(&list).map_err(|e| e.to_string())
}

pub fn procroute_detect_ai_apps(specs_json: String) -> Result<String, String> {
    let trimmed = specs_json.trim_start();
    if trimmed.starts_with('{') {
        let cmd: AppCommand = serde_json::from_str(trimmed)
            .map_err(|e| format!("Invalid app command payload: {e}"))?;
        return match cmd {
            AppCommand::ScanInstalledApps => {
                let apps = installed_apps::scan_installed_apps();
                serde_json::to_string(&apps).map_err(|e| e.to_string())
            }
            AppCommand::ResolveAppExecutables { exe_path } => {
                let info = installed_apps::resolve_app_executables(&exe_path)?;
                serde_json::to_string(&info).map_err(|e| e.to_string())
            }
            AppCommand::ExtractIcons { targets } => {
                let map = installed_apps::extract_icons_batch(&targets);
                serde_json::to_string(&map).map_err(|e| e.to_string())
            }
        };
    }
    let specs: Vec<aiapps::AiAppDetectSpec> =
        serde_json::from_str(trimmed).map_err(|e| format!("Invalid detect specs: {e}"))?;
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
