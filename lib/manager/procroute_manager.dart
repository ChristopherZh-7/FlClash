import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProcRouteManager extends ConsumerStatefulWidget {
  final Widget child;

  const ProcRouteManager({super.key, required this.child});

  @override
  ConsumerState<ProcRouteManager> createState() => _ProcRouteManagerState();
}

class _ProcRouteManagerState extends ConsumerState<ProcRouteManager> {
  Timer? _syncTimer;
  Timer? _aiAppsTimer;

  @override
  void initState() {
    super.initState();
    if (!system.isWindows) {
      return;
    }
    ref.listenManual(processRoutingSettingProvider, (prev, next) {
      if (prev != next) {
        if (system.usesWinDivertProcessRouting) {
          _resyncTimers();
          unawaited(
            ref
                .read(procRouteActionProvider.notifier)
                .syncNow(fetchFlows: next.enabled),
          );
        } else if (system.usesCoreProcessRouting) {
          unawaited(
            ref
                .read(procRouteActionProvider.notifier)
                .applyCoreProcessRouting(),
          );
        }
      }
    });
    ref.listenManual(listenerYamlPlanProvider, (prev, next) {
      if (prev != next &&
          system.usesWinDivertProcessRouting &&
          ref.read(processRoutingSettingProvider).enabled) {
        unawaited(
          ref.read(procRouteActionProvider.notifier).syncNow(fetchFlows: true),
        );
      }
    });
    if (system.usesCoreProcessRouting) {
      void refresh() =>
          unawaited(ref.read(procRouteActionProvider.notifier).syncNow());
      ref.listenManual(
        patchClashConfigProvider.select((s) => (s.tun.enable, s.mode)),
        (_, _) => refresh(),
      );
      ref.listenManual(proxyStateProvider, (_, _) => refresh());
      ref.listenManual(listenerYamlPlanProvider, (_, _) => refresh());
      ref.listenManual(coreStatusProvider, (_, _) => refresh());
    }
    ref.listenManual(isStartProvider, (prev, next) {
      if (prev != next) {
        if (system.usesWinDivertProcessRouting &&
            ref.read(processRoutingSettingProvider).enabled) {
          unawaited(
            ref
                .read(procRouteActionProvider.notifier)
                .syncNow(fetchFlows: true),
          );
        }
        if (next) {
          unawaited(
            ref.read(procRouteActionProvider.notifier).refreshListenerStats(),
          );
        }
      }
    });
    ref.listenManual(currentPageLabelProvider, (prev, next) {
      if (prev != next) {
        _onPageChanged(next);
      }
    });
    ref.listenManual(appVisibleProvider, (_, _) => _resyncTimers());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (!system.supportsProcessRouting) {
        if (ref.read(processRoutingSettingProvider).enabled) {
          ref
              .read(processRoutingSettingProvider.notifier)
              .update((state) => state.copyWith(enabled: false));
        }
        ref.read(procRouteSnapshotProvider.notifier).value = ProcSyncSnapshot(
          component: system.isWindowsArm64 ? 'unsupportedArm64' : 'unsupported',
        );
        return;
      }
      _resyncTimers();
      if (system.usesCoreProcessRouting) {
        unawaited(ref.read(procRouteActionProvider.notifier).syncNow());
      } else if (ref.read(processRoutingSettingProvider).enabled) {
        unawaited(
          ref.read(procRouteActionProvider.notifier).syncNow(fetchFlows: true),
        );
      }
    });
  }

  void _onPageChanged(PageLabel page) {
    _resyncTimers();
    final action = ref.read(procRouteActionProvider.notifier);
    if (page == PageLabel.processRouting || page == PageLabel.aiApps) {
      unawaited(action.refreshInstalledApps());
      unawaited(action.refreshAiAppsDetection());
      if (system.supportsProcessRouting) {
        unawaited(action.refreshRunningProcesses());
        unawaited(action.syncNow(fetchFlows: true));
      }
    } else if (page == PageLabel.listeners) {
      unawaited(action.refreshListenerStats());
    }
  }

  void _resyncTimers() {
    if (!system.supportsProcessRouting || !mounted) {
      _syncTimer?.cancel();
      _syncTimer = null;
      _aiAppsTimer?.cancel();
      _aiAppsTimer = null;
      return;
    }
    final visible = ref.read(appVisibleProvider);
    final page = ref.read(currentPageLabelProvider);
    final enabled = ref.read(processRoutingSettingProvider).enabled;
    final needProcPoll =
        system.usesWinDivertProcessRouting &&
        visible &&
        (enabled ||
            page == PageLabel.processRouting ||
            page == PageLabel.aiApps);
    if (needProcPoll) {
      _syncTimer ??= Timer.periodic(const Duration(milliseconds: 1500), (_) {
        if (!mounted) {
          return;
        }
        final pageNow = ref.read(currentPageLabelProvider);
        final fetchFlows =
            ref.read(processRoutingSettingProvider).enabled ||
            pageNow == PageLabel.processRouting ||
            pageNow == PageLabel.aiApps;
        unawaited(
          ref
              .read(procRouteActionProvider.notifier)
              .syncNow(fetchFlows: fetchFlows),
        );
      });
    } else {
      _syncTimer?.cancel();
      _syncTimer = null;
    }

    final needAiPoll = visible && page == PageLabel.aiApps;
    if (needAiPoll) {
      _aiAppsTimer ??= Timer.periodic(const Duration(seconds: 3), (_) {
        if (!mounted) {
          return;
        }
        final action = ref.read(procRouteActionProvider.notifier);
        unawaited(action.refreshAiAppsDetection());
        if (system.supportsProcessRouting) {
          unawaited(action.refreshRunningProcesses());
        }
      });
    } else {
      _aiAppsTimer?.cancel();
      _aiAppsTimer = null;
    }
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    _aiAppsTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
