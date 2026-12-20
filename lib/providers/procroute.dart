import 'dart:async';
import 'dart:convert';
import 'dart:io' show Directory, File, Platform;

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

typedef AppIconRequest = ({String key, String targetKind, String targetValue});

abstract class ProcRouteBridge {
  Future<List<RunningProcess>> listProcesses();

  Future<List<AiAppDetectResult>> detectAiApps(List<AiAppCatalogEntry> catalog);

  Future<List<InstalledApp>> scanInstalledApps();

  Future<InstalledApp?> resolveAppExecutables(String exePath);

  Future<Map<String, String>> extractAppIcons(List<AppIconRequest> targets);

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
  Future<List<InstalledApp>> scanInstalledApps() async {
    if (!system.isWindows) {
      return const [];
    }
    try {
      final raw = await rust_api
          .procrouteDetectAiApps(
            specsJson: json.encode(const {'op': 'scan_installed_apps'}),
          )
          .timeout(const Duration(seconds: 12));
      final list = json.decode(raw) as List<dynamic>;
      return [
        for (final item in list)
          InstalledApp.fromJson(Map<String, Object?>.from(item as Map)),
      ];
    } catch (error) {
      commonPrint.log(
        'scanInstalledApps failed: $error',
        logLevel: LogLevel.warning,
      );
      return const [];
    }
  }

  @override
  Future<InstalledApp?> resolveAppExecutables(String exePath) async {
    if (!system.isWindows || exePath.trim().isEmpty) {
      return null;
    }
    try {
      final raw = await rust_api
          .procrouteDetectAiApps(
            specsJson: json.encode({
              'op': 'resolve_app_executables',
              'exe_path': exePath,
            }),
          )
          .timeout(const Duration(seconds: 8));
      return InstalledApp.fromJson(
        Map<String, Object?>.from(json.decode(raw) as Map),
      );
    } catch (error) {
      commonPrint.log(
        'resolveAppExecutables failed: $error',
        logLevel: LogLevel.warning,
      );
      return null;
    }
  }

  @override
  Future<Map<String, String>> extractAppIcons(
    List<AppIconRequest> targets,
  ) async {
    if (!system.isWindows || targets.isEmpty) {
      return const {};
    }
    try {
      final payload = {
        'op': 'extract_icons',
        'targets': [
          for (final t in targets)
            {
              'key': t.key,
              'targetKind': t.targetKind,
              'targetValue': t.targetValue,
            },
        ],
      };
      final raw = await rust_api
          .procrouteDetectAiApps(specsJson: json.encode(payload))
          .timeout(const Duration(seconds: 10));
      final decoded = Map<String, Object?>.from(json.decode(raw) as Map);
      return {
        for (final entry in decoded.entries)
          if (entry.value is String && (entry.value as String).isNotEmpty)
            entry.key: entry.value as String,
      };
    } catch (error) {
      commonPrint.log(
        'extractAppIcons failed: $error',
        logLevel: LogLevel.warning,
      );
      return const {};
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
        component: system.usesCoreProcessRouting
            ? 'stopped'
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
        : system.usesCoreProcessRouting
        ? 'stopped'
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

class _InstalledAppsNotifier extends Notifier<List<InstalledApp>> {
  @override
  List<InstalledApp> build() => const [];

  void setApps(List<InstalledApp> apps) => state = apps;
}

final installedAppsProvider =
    NotifierProvider<_InstalledAppsNotifier, List<InstalledApp>>(
      _InstalledAppsNotifier.new,
    );

class _AppIconsNotifier extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const {};

  void putAll(Map<String, String> entries) {
    if (entries.isEmpty) {
      return;
    }
    var changed = false;
    final next = {...state};
    for (final entry in entries.entries) {
      if (entry.value.isNotEmpty && next[entry.key] != entry.value) {
        next[entry.key] = entry.value;
        changed = true;
      }
    }
    if (changed) {
      state = next;
    }
  }
}

final appIconsProvider =
    NotifierProvider<_AppIconsNotifier, Map<String, String>>(
      _AppIconsNotifier.new,
    );

String appIconKeyFor(String targetKind, String targetValue) =>
    '${targetKind.toLowerCase()}:${targetValue.toLowerCase()}';

bool _ruleMatchesProcessIdentity(
  ProcessRule rule, {
  required String processName,
  required String processPath,
}) {
  final normName = processName.trim().toLowerCase();
  final normPath = normalizeProcessPattern(processPath).toLowerCase();
  final baseFromPath = normPath.isNotEmpty
      ? basenameOfWindowsPath(normPath).toLowerCase()
      : '';
  for (final entry in rule.processes) {
    final pat = normalizeProcessPattern(entry.pattern).toLowerCase();
    if (pat.isEmpty) {
      continue;
    }
    if (entry.kind == ProcessMatchKind.path) {
      if (normPath.isNotEmpty && normPath == pat) {
        return true;
      }
    } else {
      if (normName.isNotEmpty && normName == pat) {
        return true;
      }
      if (baseFromPath.isNotEmpty && baseFromPath == pat) {
        return true;
      }
    }
  }
  return false;
}

/// Computes live Upload / Download / Conns telemetry for a routed app card by
/// combining WinDivert [ProcSyncSnapshot.flows] (x64) and Mihomo [TrackerInfo]
/// connections (ARM64 and x64).
AppTrafficStats computeAppTrafficStats(
  ProcessRule rule, {
  required ProcSyncSnapshot snapshot,
  required List<TrackerInfo> trackers,
  ListenerStat? listener,
}) {
  if (snapshot.component == 'appsOnly' &&
      listener != null &&
      listener.running) {
    return AppTrafficStats(
      uploadBytes: listener.totalUp,
      downloadBytes: listener.totalDown,
      connections: listener.connections,
      upBps: listener.up,
      downBps: listener.down,
    );
  }
  var flowUp = 0;
  var flowDown = 0;
  var flowConns = 0;
  for (final flow in snapshot.flows) {
    final matched =
        flow.ruleId == rule.id ||
        (flow.ruleId == null &&
            flow.exePath != null &&
            _ruleMatchesProcessIdentity(
              rule,
              processName: basenameOfWindowsPath(flow.exePath!),
              processPath: flow.exePath!,
            ));
    if (matched) {
      flowUp += flow.sent;
      flowDown += flow.received;
      flowConns++;
    }
  }

  var coreUp = 0;
  var coreDown = 0;
  var coreConns = 0;
  var coreUpBps = 0;
  var coreDownBps = 0;
  for (final tracker in trackers) {
    if (_ruleMatchesProcessIdentity(
      rule,
      processName: tracker.metadata.process,
      processPath: tracker.metadata.processPath,
    )) {
      coreUp += tracker.upload;
      coreDown += tracker.download;
      coreConns++;
      coreUpBps += tracker.uploadSpeed ?? 0;
      coreDownBps += tracker.downloadSpeed ?? 0;
    }
  }

  final rate = snapshot.ruleRates[rule.id];
  return AppTrafficStats(
    uploadBytes: flowUp >= coreUp ? flowUp : coreUp,
    downloadBytes: flowDown >= coreDown ? flowDown : coreDown,
    connections: flowConns >= coreConns ? flowConns : coreConns,
    upBps: (rate?.upBps ?? 0) >= coreUpBps ? (rate?.upBps ?? 0) : coreUpBps,
    downBps: (rate?.downBps ?? 0) >= coreDownBps
        ? (rate?.downBps ?? 0)
        : coreDownBps,
  );
}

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
  Future<List<InstalledApp>>? _scanningInstalledApps;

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
    final iconCache = <String, String>{};
    for (final item in results) {
      if (item.targetKind != null &&
          item.targetValue != null &&
          item.localIcon != null &&
          item.localIcon!.isNotEmpty) {
        iconCache[appIconKeyFor(item.targetKind!, item.targetValue!)] =
            item.localIcon!;
      }
    }
    if (iconCache.isNotEmpty) {
      ref.read(appIconsProvider.notifier).putAll(iconCache);
    }
    return map;
  }

  Future<List<InstalledApp>> refreshInstalledApps() {
    final inflight = _scanningInstalledApps;
    if (inflight != null) {
      return inflight;
    }
    final task = () async {
      try {
        final apps = await _bridge.scanInstalledApps();
        ref.read(installedAppsProvider.notifier).setApps(apps);
        final iconCache = <String, String>{};
        for (final app in apps) {
          if (app.localIcon != null && app.localIcon!.isNotEmpty) {
            iconCache[app.iconCacheKey] = app.localIcon!;
          }
        }
        if (iconCache.isNotEmpty) {
          ref.read(appIconsProvider.notifier).putAll(iconCache);
        }
        unawaited(ensureIconsForRoutedRules(apps));
        return apps;
      } finally {
        _scanningInstalledApps = null;
      }
    }();
    _scanningInstalledApps = task;
    return task;
  }

  Future<void> ensureIconsForTargets(List<AppIconRequest> targets) async {
    if (targets.isEmpty) {
      return;
    }
    final cached = ref.read(appIconsProvider);
    final seen = <String>{};
    final missing = <AppIconRequest>[];
    for (final target in targets) {
      if (target.key.isEmpty || target.targetValue.isEmpty) {
        continue;
      }
      if (!cached.containsKey(target.key) && seen.add(target.key)) {
        missing.add(target);
      }
    }
    if (missing.isEmpty) {
      return;
    }
    final extracted = await _bridge.extractAppIcons(missing);
    if (extracted.isNotEmpty) {
      ref.read(appIconsProvider.notifier).putAll(extracted);
    }
  }

  ({String targetKind, String targetValue})? resolveAppTargetForRule(
    ProcessRule rule, {
    List<InstalledApp>? installedApps,
    Map<String, AiAppDetectResult>? aiDetect,
  }) {
    if (rule.appTargetKind != null &&
        rule.appTargetKind!.isNotEmpty &&
        rule.appTargetValue != null &&
        rule.appTargetValue!.isNotEmpty) {
      return (
        targetKind: rule.appTargetKind!,
        targetValue: rule.appTargetValue!,
      );
    }
    if (rule.aiAppId != null) {
      final Map<String, AiAppDetectResult> detectMap =
          aiDetect ?? ref.read(aiAppsDetectProvider);
      final detect = detectMap[rule.aiAppId!];
      if (detect?.targetKind != null && detect?.targetValue != null) {
        return (
          targetKind: detect!.targetKind!,
          targetValue: detect.targetValue!,
        );
      }
    }
    for (final entry in rule.processes) {
      if (entry.kind == ProcessMatchKind.path &&
          validateExePath(entry.pattern) == null) {
        return (targetKind: 'exe', targetValue: entry.pattern);
      }
    }
    final List<InstalledApp> apps =
        installedApps ?? ref.read(installedAppsProvider);
    final ruleNames = {
      for (final p in rule.processes)
        basenameOfWindowsPath(p.pattern).toLowerCase(),
    };
    if (ruleNames.isNotEmpty) {
      for (final app in apps) {
        if (app.processes.any((p) => ruleNames.contains(p.toLowerCase()))) {
          return (targetKind: app.targetKind, targetValue: app.targetValue);
        }
      }
    }
    for (final learned in rule.learnedPaths) {
      if (validateExePath(learned) == null) {
        return (targetKind: 'exe', targetValue: learned);
      }
    }
    return null;
  }

  Future<void> ensureIconsForRoutedRules([
    List<InstalledApp>? installedApps,
  ]) async {
    final rules = ref.read(processRoutingSettingProvider).rules;
    if (rules.isEmpty) {
      return;
    }
    final targets = <AppIconRequest>[];
    for (final rule in rules) {
      final target = resolveAppTargetForRule(
        rule,
        installedApps: installedApps,
      );
      if (target != null) {
        targets.add((
          key: appIconKeyFor(target.targetKind, target.targetValue),
          targetKind: target.targetKind,
          targetValue: target.targetValue,
        ));
      }
    }
    await ensureIconsForTargets(targets);
  }

  Future<InstalledApp?> resolveCustomApp(String exePath) async {
    final resolved = await _bridge.resolveAppExecutables(exePath);
    if (resolved != null &&
        resolved.localIcon != null &&
        resolved.localIcon!.isNotEmpty) {
      ref.read(appIconsProvider.notifier).putAll({
        resolved.iconCacheKey: resolved.localIcon!,
      });
    }
    return resolved;
  }

  ProcessRule addInstalledApp(
    InstalledApp app, {
    ProcessTargetKind? targetKind,
    String? targetValue,
    ProcessFaultPolicy onFault = ProcessFaultPolicy.block,
    String? aiAppId,
  }) {
    final current = ref.read(processRoutingSettingProvider);
    final appProcSet = {for (final p in app.processes) p.toLowerCase()};
    final existing = current.rules.where((r) {
      if (aiAppId != null && r.aiAppId == aiAppId) {
        return true;
      }
      if (r.appTargetKind == app.targetKind &&
          r.appTargetValue?.toLowerCase() == app.targetValue.toLowerCase()) {
        return true;
      }
      return r.processes.isNotEmpty &&
          r.processes.any(
            (p) =>
                p.kind == ProcessMatchKind.name &&
                appProcSet.contains(p.pattern.toLowerCase()),
          );
    }).firstOrNull;

    final entries = <ProcessEntry>[];
    final seen = <String>{};
    for (final proc in app.processes) {
      final cleaned = normalizeProcessPattern(proc);
      if (cleaned.isNotEmpty && seen.add(cleaned.toLowerCase())) {
        entries.add(
          ProcessEntry(pattern: cleaned, kind: ProcessMatchKind.name),
        );
      }
    }
    if (entries.isEmpty && app.targetKind == 'exe') {
      final base = basenameOfWindowsPath(app.targetValue);
      if (base.isNotEmpty) {
        entries.add(ProcessEntry(pattern: base, kind: ProcessMatchKind.name));
      }
    }

    final resolvedKind = targetKind ?? ProcessTargetKind.defaultProxy;
    final rule = existing != null
        ? existing.copyWith(
            enabled: true,
            processes: entries.isNotEmpty ? entries : existing.processes,
            appTargetKind: app.targetKind,
            appTargetValue: app.targetValue,
            appInstallDir: app.installDir ?? existing.appInstallDir,
            aiAppId: aiAppId ?? existing.aiAppId,
          )
        : ProcessRule(
            id: aiAppId != null ? 'aiapp_$aiAppId' : snowflake.id.toString(),
            name: app.name,
            enabled: true,
            processes: entries,
            targetKind: resolvedKind,
            targetValue: targetValue,
            onFault: onFault,
            resetOnChange: true,
            aiAppId: aiAppId,
            appTargetKind: app.targetKind,
            appTargetValue: app.targetValue,
            appInstallDir: app.installDir,
          );

    if (app.localIcon != null && app.localIcon!.isNotEmpty) {
      ref.read(appIconsProvider.notifier).putAll({
        app.iconCacheKey: app.localIcon!,
      });
    } else if (app.targetValue.isNotEmpty) {
      unawaited(
        ensureIconsForTargets([
          (
            key: app.iconCacheKey,
            targetKind: app.targetKind,
            targetValue: app.targetValue,
          ),
        ]),
      );
    }

    saveProcessRule(rule);
    if (!ref.read(processRoutingSettingProvider).enabled &&
        system.supportsProcessRouting) {
      setMasterEnabled(true);
    }
    return rule;
  }

  void updateRuleTarget(
    String ruleId, {
    required ProcessTargetKind targetKind,
    String? targetValue,
  }) {
    final current = ref.read(processRoutingSettingProvider);
    final target = current.rules.where((item) => item.id == ruleId).firstOrNull;
    if (target == null) {
      return;
    }
    saveProcessRule(
      target.copyWith(
        targetKind: targetKind,
        targetValue: switch (targetKind) {
          ProcessTargetKind.proxy || ProcessTargetKind.listener => targetValue,
          _ => null,
        },
      ),
    );
  }

  void toggleRuleFaultPolicy(String ruleId) {
    final current = ref.read(processRoutingSettingProvider);
    final target = current.rules.where((item) => item.id == ruleId).firstOrNull;
    if (target == null) {
      return;
    }
    final nextFault = target.onFault == ProcessFaultPolicy.block
        ? ProcessFaultPolicy.direct
        : ProcessFaultPolicy.block;
    saveProcessRule(target.copyWith(onFault: nextFault));
  }

  Future<String> launchRuleApp(ProcessRule rule) async {
    if (!system.supportsProcessRouting) {
      throw MessageException(
        system.isWindowsArm64
            ? currentAppLocalizations.procArm64Unsupported
            : currentAppLocalizations.procWindowsOnly,
      );
    }
    final target = resolveAppTargetForRule(rule);
    if (target == null) {
      throw MessageException('${rule.name} is not installed');
    }
    if (!rule.enabled) {
      saveProcessRule(rule.copyWith(enabled: true));
    }
    if (system.usesCoreProcessRouting) {
      await _prepareCoreLaunch();
    } else if (!ref.read(processRoutingSettingProvider).enabled) {
      setMasterEnabled(true);
    }
    final procNames = [
      for (final p in rule.processes) basenameOfWindowsPath(p.pattern),
    ];
    return _bridge.launchAiApp(
      processes: procNames,
      targetKind: target.targetKind,
      targetValue: target.targetValue,
    );
  }

  ProcSyncSnapshot _coreSnapshot() {
    final proxy = ref.read(proxyStateProvider);
    final config = ref.read(patchClashConfigProvider);
    if (!proxy.isStart || ref.read(safeModeProvider)) {
      return const ProcSyncSnapshot(component: 'stopped');
    }
    if (config.mode != Mode.rule) {
      return const ProcSyncSnapshot(component: 'ruleModeRequired');
    }
    if (!config.tun.enable && !proxy.systemProxy) {
      return const ProcSyncSnapshot(component: 'manualProxy');
    }
    return const ProcSyncSnapshot(component: 'running', confirmed: true);
  }

  late final _router = ArmAppRouter(
    Directory('${File(Platform.resolvedExecutable).parent.path}/AppRouter'),
    (code) {
      if (ref.mounted && !_closing) {
        ref.read(procRouteSnapshotProvider.notifier).value = ProcSyncSnapshot(
          component: 'routerError',
          componentError: '应用接管进程已退出 ($code)，请重试。',
        );
      }
    },
  );
  Future<void> _pendingArm = Future.value();
  bool _closing = false;

  Future<void> applyCoreProcessRouting() async {
    if (system.usesCoreProcessRouting) await _scheduleArm(reload: true);
  }

  Future<void> enableAppsOnly() async {
    if (!system.usesCoreProcessRouting) return;
    if (!ref.read(isStartProvider)) {
      final started = await ref
          .read(setupActionProvider.notifier)
          .setRunning(true, initialize: !ref.read(initProvider));
      if (!started) throw MessageException(currentAppLocalizations.initFailed);
    }
    if (!ref.read(processRoutingSettingProvider).enabled) {
      setMasterEnabled(true);
    }
    await _scheduleArm(reload: true, switchMode: true);
  }

  Future<ProcSyncSnapshot> _scheduleArm({
    bool reload = false,
    bool switchMode = false,
  }) {
    final op = _pendingArm
        .then((_) async {
          if (_closing || !ref.mounted) {
            return const ProcSyncSnapshot(component: 'stopped');
          }
          try {
            if (reload &&
                ref.read(coreStatusProvider) == CoreStatus.connected &&
                ref.read(isStartProvider)) {
              if (!await ref
                  .read(setupActionProvider.notifier)
                  .applyProfile(silence: true)) {
                throw StateError('配置应用失败，请检查节点或订阅。');
              }
            }
            final status = _coreSnapshot();
            final routing = ref.read(processRoutingSettingProvider);
            if (!routing.enabled ||
                status.component == 'stopped' ||
                status.component == 'ruleModeRequired' ||
                (!switchMode && status.component != 'manualProxy')) {
              await _router.stop();
              return status;
            }
            final plan = AppRoutePlan.build(
              routing: routing,
              custom: ref.read(customListenersProvider),
              yaml: ref.read(listenerYamlPlanProvider),
              mixedPort: ref.read(patchClashConfigProvider).mixedPort,
            );
            if (plan.proxies.isEmpty) {
              await _router.stop();
              return const ProcSyncSnapshot(component: 'noApps');
            }
            if (ref
                .read(networkSettingProvider)
                .authentication
                .credentials
                .isNotEmpty) {
              throw StateError('当前代理端口启用了认证，本版暂不支持。');
            }
            if (!_router.running) {
              ref.read(procRouteSnapshotProvider.notifier).value =
                  const ProcSyncSnapshot(component: 'routerStarting');
            }
            var listening = false;
            for (var i = 0; i < 10 && !_closing; i++) {
              final stats = await _core.getListenerStats().timeout(
                const Duration(seconds: 3),
              );
              if (plan.accepts(stats)) {
                listening = true;
                break;
              }
              await Future<void>.delayed(const Duration(milliseconds: 250));
            }
            if (!listening) throw StateError('未找到应用专用端口，请检查选中的节点并重试。');
            if (_closing ||
                routing != ref.read(processRoutingSettingProvider)) {
              await _router.stop();
              return const ProcSyncSnapshot(component: 'stopped');
            }
            await _router.start(plan);
            if (_closing ||
                routing != ref.read(processRoutingSettingProvider) ||
                !_router.running) {
              await _router.stop();
              return const ProcSyncSnapshot(component: 'stopped');
            }
            // Disable the two global switches only after the explicit user action
            // and after every application has been associated with the driver.
            if (switchMode) {
              ref
                  .read(networkSettingProvider.notifier)
                  .update((s) => s.copyWith(systemProxy: false));
              ref
                  .read(patchClashConfigProvider.notifier)
                  .update((s) => s.copyWith.tun(enable: false));
            }
            return const ProcSyncSnapshot(
              component: 'appsOnly',
              confirmed: true,
            );
          } catch (e) {
            await _router.stop();
            return ProcSyncSnapshot(
              component: 'routerError',
              componentError: compactError(e),
            );
          }
        })
        .then((snap) {
          if (ref.mounted && !_closing) {
            ref.read(procRouteSnapshotProvider.notifier).value = snap;
          }
          return snap;
        });
    _pendingArm = op.then<void>((_) {}, onError: (Object _) {});
    return op;
  }

  Future<void> _prepareCoreLaunch() async {
    final setup = ref.read(setupActionProvider.notifier);
    if (ref.read(patchClashConfigProvider).mode != Mode.rule) {
      throw MessageException(currentAppLocalizations.procRuleModeRequired);
    }
    if (!ref.read(processRoutingSettingProvider).enabled) {
      ref
          .read(processRoutingSettingProvider.notifier)
          .update((state) => state.copyWith(enabled: true));
    }
    if (!ref.read(isStartProvider) &&
        !await setup.setRunning(true, initialize: !ref.read(initProvider))) {
      throw MessageException(currentAppLocalizations.initFailed);
    }
    if (!await setup.applyProfile(silence: true)) {
      throw MessageException(currentAppLocalizations.updateFailed);
    }
    final snap = await syncNow();
    if (!snap.confirmed) {
      throw MessageException(snap.componentError ?? '应用接管未启动');
    }
  }

  Future<ProcSyncSnapshot> syncNow({
    bool retry = false,
    bool fetchFlows = false,
  }) async {
    if (system.usesCoreProcessRouting) {
      return _scheduleArm();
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
    if (system.usesCoreProcessRouting) {
      _closing = true;
      await _pendingArm.timeout(const Duration(seconds: 2), onTimeout: () {});
      await _router.stop();
      return;
    }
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
          .value = system.usesCoreProcessRouting
          ? _coreSnapshot()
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
    if (system.usesCoreProcessRouting) {
      // ProcRouteManager applies rule changes while the core is running.
      if (enabled && !ref.read(isStartProvider)) {
        _ensureListenersRunning(startCoreIfStopped: true);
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

    if (system.usesCoreProcessRouting) {
      final existing = ruleForAiApp(app.id);
      if (existing == null || !existing.enabled) {
        setAiAppEnabled(app, true);
      }
      await _prepareCoreLaunch();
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
