import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/procroute.freezed.dart';
part 'generated/procroute.g.dart';

enum ProxyListenerType {
  mixed('mixed'),
  http('http'),
  socks('socks');

  final String value;

  const ProxyListenerType(this.value);
}

enum ListenerTargetMode { followRules, proxy, proxyWithBypass }

enum ListenerRuleMatch {
  domain('DOMAIN'),
  domainSuffix('DOMAIN-SUFFIX'),
  ipCidr('IP-CIDR');

  final String clashType;

  const ListenerRuleMatch(this.clashType);
}

enum ListenerRuleAction { proxy, direct, reject }

enum ProcessMatchKind { name, path }

enum ProcessFaultPolicy { direct, block }

enum ProcessTargetKind { defaultProxy, listener, proxy, direct, block }

@freezed
abstract class ListenerPortRule with _$ListenerPortRule {
  const factory ListenerPortRule({
    @Default(ListenerRuleMatch.domainSuffix) ListenerRuleMatch match,
    required String value,
    @Default(ListenerRuleAction.direct) ListenerRuleAction action,
  }) = _ListenerPortRule;

  factory ListenerPortRule.fromJson(Map<String, Object?> json) =>
      _$ListenerPortRuleFromJson(json);
}

@freezed
abstract class CustomListener with _$CustomListener {
  const factory CustomListener({
    required String id,
    required String name,
    @Default(true) bool enabled,
    @Default(ProxyListenerType.mixed) ProxyListenerType type,
    required int port,
    @Default(false) bool allowLan,
    @Default(ListenerTargetMode.followRules) ListenerTargetMode targetMode,
    String? targetProxy,
    @Default(true) bool bypassCn,
    @Default([]) List<ListenerPortRule> rules,
  }) = _CustomListener;

  factory CustomListener.fromJson(Map<String, Object?> json) =>
      _$CustomListenerFromJson(json);
}

@freezed
abstract class ListenerStat with _$ListenerStat {
  const factory ListenerStat({
    required String name,
    @Default(false) bool running,
    @Default('') String address,
    @Default(0) int up,
    @Default(0) int down,
    @JsonKey(name: 'total-up') @Default(0) int totalUp,
    @JsonKey(name: 'total-down') @Default(0) int totalDown,
    @Default(0) int connections,
  }) = _ListenerStat;

  factory ListenerStat.fromJson(Map<String, Object?> json) =>
      _$ListenerStatFromJson(json);
}

@freezed
abstract class ProcessEntry with _$ProcessEntry {
  const factory ProcessEntry({
    required String pattern,
    @Default(ProcessMatchKind.name) ProcessMatchKind kind,
  }) = _ProcessEntry;

  factory ProcessEntry.fromJson(Map<String, Object?> json) =>
      _$ProcessEntryFromJson(json);
}

@freezed
abstract class ProcessRule with _$ProcessRule {
  const factory ProcessRule({
    required String id,
    required String name,
    @Default(true) bool enabled,
    @Default([]) List<ProcessEntry> processes,
    @Default(ProcessTargetKind.defaultProxy) ProcessTargetKind targetKind,
    String? targetValue,
    @Default(ProcessFaultPolicy.direct) ProcessFaultPolicy onFault,
    @Default(true) bool resetOnChange,
    @Default([]) List<String> learnedPaths,
    String? aiAppId,
    String? appTargetKind,
    String? appTargetValue,
    String? appInstallDir,
  }) = _ProcessRule;

  factory ProcessRule.fromJson(Map<String, Object?> json) =>
      _$ProcessRuleFromJson(json);
}

@freezed
abstract class ProcessRoutingConfig with _$ProcessRoutingConfig {
  const factory ProcessRoutingConfig({
    @Default(false) bool enabled,
    @Default([]) List<ProcessRule> rules,
  }) = _ProcessRoutingConfig;

  factory ProcessRoutingConfig.fromJson(Map<String, Object?> json) =>
      _$ProcessRoutingConfigFromJson(json);
}

const defaultProcessRoutingConfig = ProcessRoutingConfig();

@freezed
abstract class ListenerYamlPlan with _$ListenerYamlPlan {
  const factory ListenerYamlPlan({
    @Default([]) List<Map<String, dynamic>> listeners,
    @Default({}) Map<String, List<String>> subRules,
    @Default({}) Map<String, int> hiddenRulePorts,
    @Default(false) bool overrideMixedPortToZero,
  }) = _ListenerYamlPlan;
}

@freezed
abstract class RunningProcess with _$RunningProcess {
  const factory RunningProcess({
    required int pid,
    required String name,
    required String exePath,
  }) = _RunningProcess;

  factory RunningProcess.fromJson(Map<String, Object?> json) =>
      _$RunningProcessFromJson(json);
}

@freezed
abstract class ProcRuleRate with _$ProcRuleRate {
  const factory ProcRuleRate({@Default(0) int upBps, @Default(0) int downBps}) =
      _ProcRuleRate;

  factory ProcRuleRate.fromJson(Map<String, Object?> json) =>
      _$ProcRuleRateFromJson(json);
}

@freezed
abstract class ProcFlow with _$ProcFlow {
  const factory ProcFlow({
    required int pid,
    @JsonKey(name: 'rule_id') String? ruleId,
    @JsonKey(name: 'exe_path') String? exePath,
    required String host,
    required int port,
    @Default(false) bool udp,
    @JsonKey(name: 'age_ms') int? ageMs,
    @Default(0) int sent,
    @Default(0) int received,
  }) = _ProcFlow;

  factory ProcFlow.fromJson(Map<String, Object?> json) =>
      _$ProcFlowFromJson(json);
}

@freezed
abstract class ProcLearnedPath with _$ProcLearnedPath {
  const factory ProcLearnedPath({
    @JsonKey(name: 'rule_id') required String ruleId,
    required String path,
  }) = _ProcLearnedPath;

  factory ProcLearnedPath.fromJson(Map<String, Object?> json) =>
      _$ProcLearnedPathFromJson(json);
}

@freezed
abstract class ProcInterruption with _$ProcInterruption {
  const factory ProcInterruption({
    @JsonKey(name: 'at_unix') required int atUnix,
    required String reason,
  }) = _ProcInterruption;

  factory ProcInterruption.fromJson(Map<String, Object?> json) =>
      _$ProcInterruptionFromJson(json);
}

@freezed
abstract class ProcRuleStatus with _$ProcRuleStatus {
  const factory ProcRuleStatus({
    required String id,
    String? action,
    String? reason,
  }) = _ProcRuleStatus;

  factory ProcRuleStatus.fromJson(Map<String, Object?> json) =>
      _$ProcRuleStatusFromJson(json);
}

@freezed
abstract class ProcSvcStatus with _$ProcSvcStatus {
  const factory ProcSvcStatus({
    required int version,
    @JsonKey(name: 'owner_sid') required String ownerSid,
    @JsonKey(name: 'last_interruption') ProcInterruption? lastInterruption,
    @JsonKey(name: 'truncated_flows') @Default(false) bool truncatedFlows,
    @Default([]) List<String> conflicts,
    @Default([]) List<ProcRuleStatus> rules,
    @Default([]) List<ProcLearnedPath> learned,
  }) = _ProcSvcStatus;

  factory ProcSvcStatus.fromJson(Map<String, Object?> json) =>
      _$ProcSvcStatusFromJson(json);
}

@freezed
abstract class ProcSyncSnapshot with _$ProcSyncSnapshot {
  const factory ProcSyncSnapshot({
    @Default('notInstalled') String component,
    String? componentError,
    @Default(false) bool confirmed,
    @Default([]) List<String> applyErrors,
    ProcSvcStatus? status,
    @Default([]) List<ProcFlow> flows,
    @Default({}) Map<String, ProcRuleRate> ruleRates,
    @Default([]) List<ProcLearnedPath> learned,
  }) = _ProcSyncSnapshot;

  factory ProcSyncSnapshot.fromJson(Map<String, Object?> json) =>
      _$ProcSyncSnapshotFromJson(json);
}

@freezed
abstract class StorePackageEvent with _$StorePackageEvent {
  const factory StorePackageEvent({
    required String fullName,
    required String installedPath,
  }) = _StorePackageEvent;

  factory StorePackageEvent.fromJson(Map<String, Object?> json) =>
      _$StorePackageEventFromJson(json);
}

@freezed
abstract class AiAppInstallSource with _$AiAppInstallSource {
  const factory AiAppInstallSource({
    required String type,
    String? family,
    @JsonKey(name: 'app_id') String? appId,
    String? path,
  }) = _AiAppInstallSource;

  factory AiAppInstallSource.fromJson(Map<String, Object?> json) =>
      _$AiAppInstallSourceFromJson(json);
}

@freezed
abstract class AiAppCatalogEntry with _$AiAppCatalogEntry {
  const factory AiAppCatalogEntry({
    required String id,
    required String name,
    required String icon,
    @JsonKey(name: 'download_url') required String downloadUrl,
    @JsonKey(name: 'test_url') required String testUrl,
    @JsonKey(name: 'on_fault') @Default('Block') String onFault,
    @Default([]) List<AiAppInstallSource> install,
    @Default([]) List<String> processes,
  }) = _AiAppCatalogEntry;

  factory AiAppCatalogEntry.fromJson(Map<String, Object?> json) =>
      _$AiAppCatalogEntryFromJson(json);
}

@freezed
abstract class AiAppDetectResult with _$AiAppDetectResult {
  const factory AiAppDetectResult({
    required String id,
    @Default(false) bool installed,
    @Default(false) bool running,
    String? targetKind,
    String? targetValue,
    String? localIcon,
  }) = _AiAppDetectResult;

  factory AiAppDetectResult.fromJson(Map<String, Object?> json) =>
      _$AiAppDetectResultFromJson(json);
}

class InstalledApp {
  final String id;
  final String name;
  final String source;
  final String targetKind;
  final String targetValue;
  final String? installDir;
  final List<String> processes;
  final bool running;
  final String? localIcon;

  const InstalledApp({
    required this.id,
    required this.name,
    required this.source,
    required this.targetKind,
    required this.targetValue,
    this.installDir,
    this.processes = const [],
    this.running = false,
    this.localIcon,
  });

  String get iconCacheKey =>
      '${targetKind.toLowerCase()}:${targetValue.toLowerCase()}';

  factory InstalledApp.fromJson(Map<String, Object?> json) {
    final rawProcs = json['processes'] as List<dynamic>? ?? const [];
    return InstalledApp(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      source: json['source'] as String? ?? 'startMenu',
      targetKind: json['targetKind'] as String? ?? 'exe',
      targetValue: json['targetValue'] as String? ?? '',
      installDir: json['installDir'] as String?,
      processes: [for (final item in rawProcs) item.toString()],
      running: json['running'] as bool? ?? false,
      localIcon: json['localIcon'] as String?,
    );
  }
}

class AppTrafficStats {
  final int uploadBytes;
  final int downloadBytes;
  final int connections;
  final int upBps;
  final int downBps;

  const AppTrafficStats({
    this.uploadBytes = 0,
    this.downloadBytes = 0,
    this.connections = 0,
    this.upBps = 0,
    this.downBps = 0,
  });

  static const zero = AppTrafficStats();
}
