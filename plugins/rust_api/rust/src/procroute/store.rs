use serde::Serialize;

#[derive(Serialize, Clone, Debug, PartialEq, Eq)]
#[serde(rename_all = "camelCase")]
pub struct StorePackageEvent {
    pub full_name: String,
    pub installed_path: String,
}

#[cfg(windows)]
mod imp {
    use super::StorePackageEvent;
    use std::sync::{Mutex, OnceLock};
    use windows::core::HSTRING;
    use windows::ApplicationModel::{
        PackageCatalog, PackageInstallingEventArgs, PackageUpdatingEventArgs,
    };
    use windows::Foundation::TypedEventHandler;

    struct Watcher {
        _catalog: PackageCatalog,
        _installing: i64,
        _updating: i64,
    }

    unsafe impl Send for Watcher {}
    unsafe impl Sync for Watcher {}

    static EVENTS: OnceLock<Mutex<Vec<StorePackageEvent>>> = OnceLock::new();
    static WATCHER: OnceLock<Option<Watcher>> = OnceLock::new();

    fn queue() -> &'static Mutex<Vec<StorePackageEvent>> {
        EVENTS.get_or_init(Default::default)
    }

    fn ensure_started() {
        let _ = WATCHER.get_or_init(|| {
            let catalog = PackageCatalog::OpenForCurrentUser().ok()?;
            let push = |pkg: windows::core::Result<windows::ApplicationModel::Package>| -> windows::core::Result<()> {
                let pkg = pkg?;
                let full_name: HSTRING = pkg.Id()?.FullName()?;
                let installed_path: HSTRING = pkg.InstalledPath()?;
                queue().lock().unwrap_or_else(|e| e.into_inner()).push(StorePackageEvent {
                    full_name: full_name.to_string_lossy(),
                    installed_path: installed_path.to_string_lossy(),
                });
                Ok(())
            };
            let installing = catalog
                .PackageInstalling(&TypedEventHandler::<
                    PackageCatalog,
                    PackageInstallingEventArgs,
                >::new(move |_, args| {
                    if let Some(args) = args.as_ref() {
                        if args.IsComplete()? {
                            let _ = push(args.Package());
                        }
                    }
                    Ok(())
                }))
                .ok()?;
            let updating = match catalog.PackageUpdating(&TypedEventHandler::<
                PackageCatalog,
                PackageUpdatingEventArgs,
            >::new(move |_, args| {
                if let Some(args) = args.as_ref() {
                    if args.IsComplete()? {
                        let _ = push(args.TargetPackage());
                    }
                }
                Ok(())
            })) {
                Ok(token) => token,
                Err(_) => {
                    let _ = catalog.RemovePackageInstalling(installing);
                    return None;
                }
            };
            Some(Watcher {
                _catalog: catalog,
                _installing: installing,
                _updating: updating,
            })
        });
    }

    pub fn poll_events() -> Vec<StorePackageEvent> {
        ensure_started();
        let mut guard = queue().lock().unwrap_or_else(|e| e.into_inner());
        std::mem::take(&mut *guard)
    }
}

#[cfg(windows)]
pub fn poll_events() -> Vec<StorePackageEvent> {
    imp::poll_events()
}

#[cfg(not(windows))]
pub fn poll_events() -> Vec<StorePackageEvent> {
    Vec::new()
}
