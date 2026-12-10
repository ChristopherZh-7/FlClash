import 'dart:async';
import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/core.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:rust_api/rust_api.dart' as rust_api;

part 'generated/procroute.g.dart';

abstract class ProcRouteBridge {
  Future<List<RunningProcess>> listProcesses();

  Future<List<AiAppDetectResult>> detectAiApps(List<AiAppCatalogEntry> catalog);

  Future<String> launchAiApp({
    required List<String> processes,
    required String targetKind,
    required String targetValue,
  });

  Future<List<StorePackageEvent>> pollStoreEvents();

  Future<ProcSyncSnapshot> sync({
    required Map<String, dynamic> desired,
    required bool retry,
    required bool fetchFlows,
  });

  Future<bool> goodbye();

  Future<void> cleanupFilters();

  Future<void> serviceCommand(String action);
}

class RustProcRouteBridge implements ProcRouteBridge {
  const RustProcRouteBridge();

  @override
  Future<List<RunningProcess>> listProcesses() async {
    if (!system.isWindows) {
      return const [];
    }
    try {
      final raw = await rust_api.procrouteListProcesses().timeout(
        const Duration(seconds: 8),
      );
      final list = json.decode(raw) as List<dynamic>;
      return [
        for (final item in list)
          RunningProcess.fromJson(Map<String, Object?>.from(item as Map)),
      ];
    } catch (error) {
      commonPrint.log(
        'procrouteListProcesses failed: $error',
        logLevel: LogLevel.warning,
      );
      return const [];
    }
  }

  @override
  Future<List<AiAppDetectResult>> detectAiApps(
    List<AiAppCatalogEntry> catalog,
  ) async {
    if (!system.isWindows || catalog.isEmpty) {
      return const [];
    }
    try {
      final specs = [
        for (final entry in catalog)
          {
            'id': entry.id,
            'install': [
              for (final src in entry.install)
                {
                  'type': src.type,
                  if (src.family != null) 'family': src.family,
                  if (src.appId != null) 'app_id': src.appId,
                  if (src.path != null) 'path': src.path,
                },
            ],
            'processes': entry.processes,
          },
      ];
      final raw = await rust_api.procrouteDetectAiApps(
        specsJson: json.encode(specs),
      );
      final list = json.decode(raw) as List<dynamic>;
      return [
        for (final item in list)
          AiAppDetectResult.fromJson(Map<String, Object?>.from(item as Map)),
      ];
    } catch (error) {
      commonPrint.log(
        'procrouteDetectAiApps failed: $error',
        logLevel: LogLevel.warning,
      );
      return const [];
    }
  }

  @override
  Future<String> launchAiApp({
    required List<String> processes,
    required String targetKind,
    required String targetValue,
  }) async {
    if (!system.supportsProcessRouting) {
      throw MessageException(
        system.isWindowsArm64
            ? currentAppLocalizations.procArm64Unsupported
            : 'Windows only',
      );
    }
    return rust_api.procrouteLaunchAiApp(
      processes: processes,
      targetKind: targetKind,
      targetValue: targetValue,
    );
  }

  @override
  Future<List<StorePackageEvent>> pollStoreEvents() async {
    if (!system.usesWinDivertProcessRouting) {
      return const [];
    }
    try {
      final raw = await rust_api.procroutePollStoreEvents();
      final list = json.decode(raw) as List<dynamic>;
      return [
        for (final item in list)
          StorePackageEvent.fromJson(Map<String, Object?>.from(item as Map)),
      ];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<ProcSyncSnapshot> sync({
    required Map<String, dynamic> desired,
    required bool retry,
    required bool fetchFlows,
  }) async {
    if (!system.usesWinDivertProcessRouting) {
      return ProcSyncSnapshot(
        component: system.usesTunProcessRouting
            ? 'tunRequired'
            : system.isWindowsArm64
            ? 'unsupportedArm64'
            : 'unsupported',
      );
    }
    try {
      final raw = await rust_api.procrouteSync(
        desiredJson: json.encode(desired),
        retry: retry,
        fetchFlows: fetchFlows,
      );
      return ProcSyncSnapshot.fromJson(
        Map<String, Object?>.from(json.decode(raw) as Map),
      );
    } catch (error) {
      return ProcSyncSnapshot(
        component: 'error',
        componentError: error.toString(),
      );
    }
  }

  @override
  Future<bool> goodbye() async {
    if (!system.usesWinDivertProcessRouting) {
      return false;
    }
    try {
      return await rust_api.procrouteGoodbye();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> cleanupFilters() async {
    if (!system.usesWinDivertProcessRouting) {
      return;
    }
    await rust_api.procrouteCleanupFilters();
  }

  @override
  Future<void> serviceCommand(String action) async {
    if (!system.isWindows) {
      return;
    }
    if (action == 'install' && !system.usesWinDivertProcessRouting) {
      throw MessageException(currentAppLocalizations.procArm64Unsupported);
    }
    await rust_api.procrouteServiceCommand(action: action);
  }
}

@Riverpod(keepAlive: true)
ProcRouteBridge procRouteBridge(Ref ref) => const RustProcRouteBridge();

@Riverpod(keepAlive: true)
class ListenerStats extends _$ListenerStats with AutoDisposeNotifierMixin {
  @override
  Map<String, ListenerStat> build() => const {};
}

@Riverpod(keepAlive: true)
class ProcRouteSnapshot extends _$ProcRouteSnapshot
    with AutoDisposeNotifierMixin {
  @override
  ProcSyncSnapshot build() => ProcSyncSnapshot(
    component: !system.isWindows
        ? 'unsupported'
        : system.usesTunProcessRouting
        ? 'tunRequired'
        : system.isWindowsArm64
        ? 'unsupportedArm64'
        : 'notInstalled',
  );
}

@Riverpod(keepAlive: true)
class RunningProcesses extends _$RunningProcesses
    with AutoDisposeNotifierMixin {
  @override
  List<RunningProcess> build() => const [];
}

@Riverpod(keepAlive: true)
Future<List<AiAppCatalogEntry>> aiAppsCatalog(Ref ref) async {
  final raw = await rootBundle.loadString('assets/data/ai-apps.json');
  final decoded = Map<String, Object?>.from(json.decode(raw) as Map);
  final apps = decoded['apps'] as List<dynamic>? ?? const [];
  return [
    for (final item in apps)
      AiAppCatalogEntry.fromJson(Map<String, Object?>.from(item as Map)),
  ];
}

@Riverpod(keepAlive: true)
class AiAppsDetect extends _$AiAppsDetect with AutoDisposeNotifierMixin {
  @override
  Map<String, AiAppDetectResult> build() => const {};
}

final procRouteSessionStartUnix = DateTime.now().millisecondsSinceEpoch ~/ 1000;

class _ProcRouteAckInterruptionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void acknowledge(int atUnix) {
    if (atUnix > state) {
      state = atUnix;
    }
  }
}

final procRouteAckInterruptionAtProvider =
    NotifierProvider<_ProcRouteAckInterruptionNotifier, int>(
      _ProcRouteAckInterruptionNotifier.new,
    );

@Riverpod(keepAlive: true)
class ProcRouteTestingKeys extends _$ProcRouteTestingKeys
    with AutoDisposeNotifierMixin {
  @override
  Set<String> build() => const {};
}

@Riverpod(keepAlive: true)
class ProcRouteAction extends _$ProcRouteAction {
  CoreController get _core => ref.read(coreHandlerProvider);
  ProcRouteBridge get _bridge => ref.read(procRouteBridgeProvider);
  bool _syncing = false;
  Future<List<RunningProcess>>? _listingProcesses;

  @override
  void build() {}

  Future<void> refreshListenerStats() async {
    if (!ref.read(isStartProvider)) {
      if (ref.read(listenerStatsProvider).isNotEmpty) {
        ref.read(listenerStatsProvider.notifier).value = const {};
      }
      return;
    }
    try {
      final list = await _core.getListenerStats();
      ref.read(listenerStatsProvider.notifier).value = {
        for (final item in list) item.name: item,
      };
    } catch (error) {
      commonPrint.log(
        'getListenerStats failed: $error',
        logLevel: coreFailureLogLevel(error),
      );
    }
  }

  Future<List<RunningProcess>> refreshRunningProcesses() {
    final inflight = _listingProcesses;
    if (inflight != null) {
      return inflight;
    }
    final task = () async {
      try {
        final list = await _bridge.listProcesses();
        ref.read(runningProcessesProvider.notifier).value = list;
        return list;
      } finally {
        _listingProcesses = null;
      }
    }();
    _listingProcesses = task;
    return task;
  }

  Future<Map<String, AiAppDetectResult>> refreshAiAppsDetection() async {
    final catalog = await ref.read(aiAppsCatalogProvider.future);
    final results = await _bridge.detectAiApps(catalog);
    final map = {for (final item in results) item.id: item};
    ref.read(aiAppsDetectProvider.notifier).value = map;
    return map;
  }

  ProcSyncSnapshot _tunSnapshot() {
    final coreRunning = ref.read(isStartProvider);
    final tunEnabled = ref.read(patchClashConfigProvider).tun.enable;
    return coreRunning && tunEnabled
        ? const ProcSyncSnapshot(component: 'running', confirmed: true)
        : const ProcSyncSnapshot(component: 'tunRequired', confirmed: false);
  }

  Future<void> applyTunProcessRouting() async {
    if (!system.usesTunProcessRouting) {
      return;
    }
    ref.read(procRouteSnapshotProvider.notifier).value = _tunSnapshot();
    if (ref.read(coreStatusProvider) == CoreStatus.connected &&
        ref.read(isStartProvider)) {
      await ref.read(setupActionProvider.notifier).applyProfile(silence: true);
    }
  }

  Future<void> enableTunForProcessRouting() async {
    if (!system.usesTunProcessRouting) {
      return;
    }
    if (!ref.read(patchClashConfigProvider).tun.enable) {
      ref
          .read(patchClashConfigProvider.notifier)
          .update((state) => state.copyWith.tun(enable: true));
    }
    if (!ref.read(processRoutingSettingProvider).enabled) {
      ref
          .read(processRoutingSettingProvider.notifier)
          .update((state) => state.copyWith(enabled: true));
    }
    if (ref.read(coreStatusProvider) == CoreStatus.connected) {
      if (!ref.read(isStartProvider)) {
        await ref
            .read(setupActionProvider.notifier)
            .setRunning(true, initialize: !ref.read(initProvider));
      }
      await ref.read(setupActionProvider.notifier).applyProfile(silence: true);
    }
    ref.read(procRouteSnapshotProvider.notifier).value = _tunSnapshot();
  }

  Future<ProcSyncSnapshot> syncNow({
    bool retry = false,
    bool fetchFlows = false,
  }) async {
    if (system.usesTunProcessRouting) {
      final snap = _tunSnapshot();
      ref.read(procRouteSnapshotProvider.notifier).value = snap;
      return snap;
    }
    if (!system.usesWinDivertProcessRouting) {
      final unsupported = ProcSyncSnapshot(
        component: system.isWindowsArm64 ? 'unsupportedArm64' : 'unsupported',
      );
      ref.read(procRouteSnapshotProvider.notifier).value = unsupported;
      return unsupported;
    }
    if (_syncing && !retry) {
      return ref.read(procRouteSnapshotProvider);
    }
    _syncing = true;
    try {
      final events = await _bridge.pollStoreEvents();
      if (events.isNotEmpty) {
        final remapped = remapStoreLearnedPaths(
          ref.read(processRoutingSettingProvider),
          events,
        );
        if (remapped != ref.read(processRoutingSettingProvider)) {
          ref.read(processRoutingSettingProvider.notifier).value = remapped;
        }
      }

      final config = ref.read(processRoutingSettingProvider);
      final customListeners = ref.read(customListenersProvider);
      final plan = ref.read(listenerYamlPlanProvider);
      final mixedPort = ref.read(patchClashConfigProvider).mixedPort;
      final auth = ref.read(networkSettingProvider).authentication;
      final coreRunning = ref.read(isStartProvider);
      final running = ref.read(runningProcessesProvider);

      final desired = buildDesiredProcState(
        processRouting: config,
        customListeners: customListeners,
        hiddenRulePorts: plan.hiddenRulePorts,
        mixedPort: mixedPort,
        coreRunning: coreRunning,
        authUsername: auth.enable ? auth.username : null,
        authPassword: auth.enable ? auth.password : null,
        runningProcesses: running,
      );

      final snapshot = await _bridge.sync(
        desired: desired,
        retry: retry,
        fetchFlows: fetchFlows,
      );
      ref.read(procRouteSnapshotProvider.notifier).value = snapshot;
      final interruption = snapshot.status?.lastInterruption;
      if (interruption != null &&
          snapshot.component == 'running' &&
          snapshot.confirmed &&
          snapshot.applyErrors.isEmpty &&
          (retry || interruption.atUnix <= procRouteSessionStartUnix)) {
        ref
            .read(procRouteAckInterruptionAtProvider.notifier)
            .acknowledge(interruption.atUnix);
      }

      if (snapshot.learned.isNotEmpty) {
        final merged = mergeLearnedPaths(
          ref.read(processRoutingSettingProvider),
          snapshot.learned,
        );
        if (merged != ref.read(processRoutingSettingProvider)) {
          ref.read(processRoutingSettingProvider.notifier).value = merged;
        }
      }
      return snapshot;
    } finally {
      _syncing = false;
    }
  }

  Future<void> goodbyeOnExit() async {
    if (!system.usesWinDivertProcessRouting) {
      return;
    }
    final snapshot = ref.read(procRouteSnapshotProvider);
    if (snapshot.component == 'running' ||
        ref.read(processRoutingSettingProvider).enabled) {
      await _bridge.goodbye();
    }
  }

  Future<void> installService() async {
    if (!system.usesWinDivertProcessRouting) {
      throw MessageException(
        system.isWindowsArm64
            ? currentAppLocalizations.procArm64Unsupported
            : currentAppLocalizations.procWindowsOnly,
      );
    }
    await _bridge.serviceCommand('install');
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await syncNow(retry: true, fetchFlows: true);
  }

  Future<void> uninstallService() async {
    await _bridge.serviceCommand('uninstall');
    if (!system.usesWinDivertProcessRouting) {
      ref
          .read(procRouteSnapshotProvider.notifier)
          .value = system.usesTunProcessRouting
          ? _tunSnapshot()
          : ProcSyncSnapshot(
              component: system.isWindowsArm64
                  ? 'unsupportedArm64'
                  : 'unsupported',
            );
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await syncNow();
  }

  Future<void> cleanupFilters() async {
    if (!system.usesWinDivertProcessRouting) {
      if (system.isWindows) {
        await _bridge.serviceCommand('cleanup');
      }
      return;
    }
    try {
      await _bridge.cleanupFilters();
    } catch (_) {
      await _bridge.serviceCommand('cleanup');
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await syncNow();
  }

  CustomListener _effectiveListenerById(String id) {
    final current = ref.read(customListenersProvider);
    if (id == defaultListenerId) {
      final patch = ref.read(patchClashConfigProvider);
      return resolveDefaultListener(
        customListeners: current,
        mixedPort: patch.mixedPort,
        allowLan: patch.allowLan,
        defaultName: currentAppLocalizations.listenerDefaultName,
      );
    }
    return current.firstWhere((item) => item.id == id);
  }

  void _ensureListenersRunning({required bool startCoreIfStopped}) {
    if (ref.read(coreStatusProvider) != CoreStatus.connected) {
      return;
    }
    if (startCoreIfStopped && !ref.read(isStartProvider)) {
      unawaited(
        globalState.safeRun(() async {
          final ok = await ref
              .read(setupActionProvider.notifier)
              .setRunning(true, initialize: !ref.read(initProvider));
          if (ok) {
            await ref
                .read(setupActionProvider.notifier)
                .applyProfile(silence: true);
            await refreshListenerStats();
          }
        }),
      );
      return;
    }
    if (ref.read(isStartProvider)) {
      unawaited(
        globalState.safeRun(() async {
          await ref
              .read(setupActionProvider.notifier)
              .applyProfile(silence: true);
          await refreshListenerStats();
        }),
      );
    }
  }

  void saveListener(CustomListener listener) {
    if (listener.id == defaultListenerId) {
      ref
          .read(patchClashConfigProvider.notifier)
          .update(
            (state) => state.copyWith(
              mixedPort: listener.port,
              allowLan: listener.allowLan,
            ),
          );
    }
    final current = ref.read(customListenersProvider);
    final index = current.indexWhere((item) => item.id == listener.id);
    final next = [...current];
    if (index >= 0) {
      next[index] = listener;
    } else if (listener.id == defaultListenerId) {
      next.insert(0, listener);
    } else {
      next.add(listener);
    }
    ref.read(customListenersProvider.notifier).value = next;
    if (ref.read(systemProxyListenerIdProvider) == listener.id &&
        (!listener.enabled || listener.type != ProxyListenerType.mixed)) {
      ref.read(systemProxyListenerIdProvider.notifier).value = null;
    }
    _ensureListenersRunning(startCoreIfStopped: listener.enabled);
  }

  void deleteListener(String id) {
    if (id == defaultListenerId) {
      return;
    }
    final next = [
      for (final item in ref.read(customListenersProvider))
        if (item.id != id) item,
    ];
    ref.read(customListenersProvider.notifier).value = next;
    if (ref.read(systemProxyListenerIdProvider) == id) {
      ref.read(systemProxyListenerIdProvider.notifier).value = null;
    }
    final routing = ref.read(processRoutingSettingProvider);
    final updatedRules = [
      for (final rule in routing.rules)
        if (rule.targetKind == ProcessTargetKind.listener &&
            rule.targetValue == id)
          rule.copyWith(
            targetKind: ProcessTargetKind.defaultProxy,
            targetValue: null,
          )
        else
          rule,
    ];
    if (updatedRules != routing.rules) {
      ref.read(processRoutingSettingProvider.notifier).value = routing.copyWith(
        rules: updatedRules,
      );
    }
    _ensureListenersRunning(startCoreIfStopped: false);
  }

  void toggleListenerEnabled(String id, bool enabled) {
    final exists =
        id == defaultListenerId ||
        ref.read(customListenersProvider).any((item) => item.id == id);
    if (!exists) {
      return;
    }
    final target = _effectiveListenerById(id);
    saveListener(target.copyWith(enabled: enabled));
  }

  void updateListenerProxy(
    String id, {
    required ListenerTargetMode mode,
    String? targetProxy,
  }) {
    final exists =
        id == defaultListenerId ||
        ref.read(customListenersProvider).any((item) => item.id == id);
    if (!exists) {
      return;
    }
    final target = _effectiveListenerById(id);
    saveListener(
      target.copyWith(
        targetMode: mode,
        targetProxy: targetProxy ?? target.targetProxy,
      ),
    );
  }

  void toggleSystemProxyForListener(String id) {
    final exists =
        id == defaultListenerId ||
        ref.read(customListenersProvider).any((item) => item.id == id);
    if (!exists) {
      return;
    }
    final target = _effectiveListenerById(id);
    if (!target.enabled || target.type != ProxyListenerType.mixed) {
      return;
    }
    final isSystemProxyOn = ref.read(networkSettingProvider).systemProxy;
    final currentId = ref.read(systemProxyListenerIdProvider);
    final isDefault = id == defaultListenerId;
    final currentlySelected = isDefault
        ? (currentId == null || currentId == defaultListenerId)
        : currentId == id;
    if (isSystemProxyOn && currentlySelected) {
      ref.read(systemProxyListenerIdProvider.notifier).value = null;
      ref
          .read(networkSettingProvider.notifier)
          .update((state) => state.copyWith(systemProxy: false));
    } else {
      ref.read(systemProxyListenerIdProvider.notifier).value = isDefault
          ? null
          : id;
      if (!isSystemProxyOn) {
        ref
            .read(networkSettingProvider.notifier)
            .update((state) => state.copyWith(systemProxy: true));
      }
      _ensureListenersRunning(startCoreIfStopped: true);
    }
  }

  String? resolveDefaultProxyTarget() {
    final groups = ref.read(currentGroupsStateProvider).value;
    if (groups.isNotEmpty) {
      return groups.first.name;
    }
    final allGroups = ref.read(groupsProvider);
    if (allGroups.isNotEmpty) {
      return allGroups.first.name;
    }
    return null;
  }

  Future<int?> testProxyDelay({
    required String proxyName,
    String? testUrl,
    String? trackingKey,
  }) async {
    final groups = ref.read(groupsProvider);
    final selectedMap = ref.read(selectedMapProvider);
    final resolved = computeRealSelectedProxyState(
      proxyName,
      groups: groups,
      selectedMap: selectedMap,
    );
    final targetProxy = resolved.proxyName;
    if (targetProxy.isEmpty || RuleTarget.ruleTargets.contains(targetProxy)) {
      return null;
    }
    final effectiveUrl = (testUrl != null && testUrl.isNotEmpty)
        ? testUrl
        : ref.read(realTestUrlProvider(resolved.testUrl));
    final key = trackingKey ?? '$effectiveUrl::$targetProxy';
    ref
        .read(procRouteTestingKeysProvider.notifier)
        .update((set) => {...set, key});
    try {
      final timeout = ref.read(appSettingProvider).delayTestTimeout;
      final delay = await _core.testDelay(
        TestDelayParams(
          proxyName: targetProxy,
          testUrl: effectiveUrl,
          timeout: timeout,
        ),
      );
      ref.read(delayDataSourceProvider.notifier).setDelay(delay);
      return delay.value;
    } catch (error) {
      commonPrint.log(
        'testProxyDelay failed for $targetProxy: $error',
        logLevel: coreFailureLogLevel(error),
      );
      return -1;
    } finally {
      ref
          .read(procRouteTestingKeysProvider.notifier)
          .update(
            (set) => {
              for (final item in set)
                if (item != key) item,
            },
          );
    }
  }

  void setMasterEnabled(bool enabled) {
    if (enabled && !system.supportsProcessRouting) {
      return;
    }
    ref
        .read(processRoutingSettingProvider.notifier)
        .update((state) => state.copyWith(enabled: enabled));
    if (system.usesTunProcessRouting) {
      if (enabled) {
        unawaited(enableTunForProcessRouting());
      } else {
        unawaited(applyTunProcessRouting());
      }
    } else if (system.usesWinDivertProcessRouting) {
      unawaited(syncNow(fetchFlows: enabled));
    }
  }

  void saveProcessRule(ProcessRule rule) {
    final current = ref.read(processRoutingSettingProvider);
    final nextRules = [...current.rules];
    final idx = nextRules.indexWhere((item) => item.id == rule.id);
    if (idx >= 0) {
      nextRules[idx] = rule;
    } else {
      nextRules.add(rule);
    }
    ref.read(processRoutingSettingProvider.notifier).value = current.copyWith(
      rules: nextRules,
    );
    unawaited(syncNow(fetchFlows: current.enabled));
  }

  void deleteProcessRule(String id) {
    final current = ref.read(processRoutingSettingProvider);
    final nextRules = [
      for (final rule in current.rules)
        if (rule.id != id) rule,
    ];
    ref.read(processRoutingSettingProvider.notifier).value = current.copyWith(
      rules: nextRules,
    );
    unawaited(syncNow(fetchFlows: current.enabled));
  }

  void toggleProcessRule(String id, bool enabled) {
    final current = ref.read(processRoutingSettingProvider);
    final target = current.rules.where((item) => item.id == id).firstOrNull;
    if (target == null) {
      return;
    }
    saveProcessRule(target.copyWith(enabled: enabled));
  }

  void removeLearnedPath(String ruleId, String path) {
    final current = ref.read(processRoutingSettingProvider);
    final target = current.rules.where((item) => item.id == ruleId).firstOrNull;
    if (target == null) {
      return;
    }
    saveProcessRule(
      target.copyWith(
        learnedPaths: [
          for (final item in target.learnedPaths)
            if (item.toLowerCase() != path.toLowerCase()) item,
        ],
      ),
    );
  }

  ProcessRule? ruleForAiApp(String appId) {
    return ref
        .read(processRoutingSettingProvider)
        .rules
        .where((rule) => rule.aiAppId == appId)
        .firstOrNull;
  }

  ProcessRule _buildDefaultAiAppRule(
    AiAppCatalogEntry app, {
    required bool enabled,
    String? proxyName,
  }) {
    final resolvedProxy = proxyName ?? resolveDefaultProxyTarget();
    return ProcessRule(
      id: 'aiapp_${app.id}',
      name: app.name,
      enabled: enabled,
      processes: [
        for (final proc in app.processes)
          ProcessEntry(pattern: proc, kind: ProcessMatchKind.name),
      ],
      targetKind: resolvedProxy != null
          ? ProcessTargetKind.proxy
          : ProcessTargetKind.defaultProxy,
      targetValue: resolvedProxy,
      onFault: app.onFault.toLowerCase() == 'block'
          ? ProcessFaultPolicy.block
          : ProcessFaultPolicy.direct,
      resetOnChange: true,
      aiAppId: app.id,
    );
  }

  void setAiAppProxy(AiAppCatalogEntry app, String? proxyName) {
    final existing = ruleForAiApp(app.id);
    if (existing != null) {
      saveProcessRule(
        existing.copyWith(
          targetKind: proxyName == null || proxyName.isEmpty
              ? ProcessTargetKind.defaultProxy
              : ProcessTargetKind.proxy,
          targetValue: proxyName == null || proxyName.isEmpty
              ? null
              : proxyName,
        ),
      );
      return;
    }
    saveProcessRule(
      _buildDefaultAiAppRule(app, enabled: false, proxyName: proxyName),
    );
  }

  void setAiAppEnabled(
    AiAppCatalogEntry app,
    bool enabled, {
    String? fallbackProxy,
  }) {
    final existing = ruleForAiApp(app.id);
    if (existing != null) {
      saveProcessRule(existing.copyWith(enabled: enabled));
      return;
    }
    saveProcessRule(
      _buildDefaultAiAppRule(app, enabled: enabled, proxyName: fallbackProxy),
    );
  }

  void disableManualRules(List<String> ruleIds) {
    if (ruleIds.isEmpty) {
      return;
    }
    final idSet = ruleIds.toSet();
    final current = ref.read(processRoutingSettingProvider);
    ref.read(processRoutingSettingProvider.notifier).value = current.copyWith(
      rules: [
        for (final rule in current.rules)
          idSet.contains(rule.id) ? rule.copyWith(enabled: false) : rule,
      ],
    );
    unawaited(syncNow(fetchFlows: current.enabled));
  }

  Future<String> launchAiApp(AiAppCatalogEntry app) async {
    if (!system.supportsProcessRouting) {
      throw MessageException(
        system.isWindowsArm64
            ? currentAppLocalizations.procArm64Unsupported
            : currentAppLocalizations.procWindowsOnly,
      );
    }
    final detectMap = await refreshAiAppsDetection();
    final info = detectMap[app.id];
    if (info == null ||
        !info.installed ||
        info.targetKind == null ||
        info.targetValue == null) {
      throw MessageException('${app.name} is not installed');
    }

    if (system.usesTunProcessRouting) {
      if (!ref.read(patchClashConfigProvider).tun.enable) {
        ref
            .read(patchClashConfigProvider.notifier)
            .update((state) => state.copyWith.tun(enable: true));
      }
      if (!ref.read(isStartProvider)) {
        await ref
            .read(setupActionProvider.notifier)
            .setRunning(true, initialize: !ref.read(initProvider));
      }
      final existing = ruleForAiApp(app.id);
      if (existing == null || !existing.enabled) {
        setAiAppEnabled(app, true);
      }
      if (!ref.read(processRoutingSettingProvider).enabled) {
        ref
            .read(processRoutingSettingProvider.notifier)
            .update((state) => state.copyWith(enabled: true));
      }
      await ref.read(setupActionProvider.notifier).applyProfile(silence: true);
      await syncNow();
      final outcome = await _bridge.launchAiApp(
        processes: app.processes,
        targetKind: info.targetKind!,
        targetValue: info.targetValue!,
      );
      unawaited(refreshAiAppsDetection());
      return outcome;
    }

    if (!ref.read(isStartProvider)) {
      await ref
          .read(setupActionProvider.notifier)
          .setRunning(true, initialize: !ref.read(initProvider));
    }

    final existing = ruleForAiApp(app.id);
    if (existing == null || !existing.enabled) {
      setAiAppEnabled(app, true);
    }
    if (!ref.read(processRoutingSettingProvider).enabled) {
      ref
          .read(processRoutingSettingProvider.notifier)
          .update((state) => state.copyWith(enabled: true));
    }

    await ref.read(setupActionProvider.notifier).applyProfile(silence: true);
    await refreshRunningProcesses();

    ProcSyncSnapshot snapshot = await syncNow(retry: true, fetchFlows: true);
    for (var i = 0; i < 6 && !snapshot.confirmed; i++) {
      if (snapshot.component != 'running') {
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 300));
      snapshot = await syncNow(fetchFlows: true);
    }

    if (snapshot.component != 'running') {
      throw MessageException(
        snapshot.componentError ??
            'Process routing service is not running (${snapshot.component})',
      );
    }

    final outcome = await _bridge.launchAiApp(
      processes: app.processes,
      targetKind: info.targetKind!,
      targetValue: info.targetValue!,
    );
    unawaited(refreshAiAppsDetection());
    return outcome;
  }
}
