import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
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
        _resyncTimers();
        unawaited(
          ref
              .read(procRouteActionProvider.notifier)
              .syncNow(fetchFlows: next.enabled),
        );
      }
    });
    ref.listenManual(listenerYamlPlanProvider, (prev, next) {
      if (prev != next && ref.read(processRoutingSettingProvider).enabled) {
        unawaited(
          ref.read(procRouteActionProvider.notifier).syncNow(fetchFlows: true),
        );
      }
    });
    ref.listenManual(isStartProvider, (prev, next) {
      if (prev != next) {
        if (ref.read(processRoutingSettingProvider).enabled) {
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
      _resyncTimers();
      if (ref.read(processRoutingSettingProvider).enabled) {
        unawaited(
          ref.read(procRouteActionProvider.notifier).syncNow(fetchFlows: true),
        );
      }
    });
  }

  void _onPageChanged(PageLabel page) {
    _resyncTimers();
    final action = ref.read(procRouteActionProvider.notifier);
    if (page == PageLabel.processRouting) {
      unawaited(action.refreshRunningProcesses());
      unawaited(action.syncNow(fetchFlows: true));
    } else if (page == PageLabel.aiApps) {
      unawaited(action.refreshAiAppsDetection());
      unawaited(action.syncNow(fetchFlows: true));
    } else if (page == PageLabel.listeners) {
      unawaited(action.refreshListenerStats());
    }
  }

  void _resyncTimers() {
    if (!system.isWindows || !mounted) {
      return;
    }
    final visible = ref.read(appVisibleProvider);
    final page = ref.read(currentPageLabelProvider);
    final enabled = ref.read(processRoutingSettingProvider).enabled;
    final needProcPoll =
        visible &&
        (enabled ||
            page == PageLabel.processRouting ||
            page == PageLabel.aiApps);
    if (needProcPoll) {
      _syncTimer ??= Timer.periodic(const Duration(milliseconds: 1500), (_) {
        if (!mounted) {
          return;
        }
        final fetchFlows =
            ref.read(processRoutingSettingProvider).enabled ||
            ref.read(currentPageLabelProvider) == PageLabel.processRouting;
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
        unawaited(
          ref.read(procRouteActionProvider.notifier).refreshAiAppsDetection(),
        );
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
