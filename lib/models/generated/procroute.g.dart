// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../procroute.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ListenerPortRule _$ListenerPortRuleFromJson(Map<String, dynamic> json) =>
    _ListenerPortRule(
      match:
          $enumDecodeNullable(_$ListenerRuleMatchEnumMap, json['match']) ??
          ListenerRuleMatch.domainSuffix,
      value: json['value'] as String,
      action:
          $enumDecodeNullable(_$ListenerRuleActionEnumMap, json['action']) ??
          ListenerRuleAction.direct,
    );

Map<String, dynamic> _$ListenerPortRuleToJson(_ListenerPortRule instance) =>
    <String, dynamic>{
      'match': _$ListenerRuleMatchEnumMap[instance.match]!,
      'value': instance.value,
      'action': _$ListenerRuleActionEnumMap[instance.action]!,
    };

const _$ListenerRuleMatchEnumMap = {
  ListenerRuleMatch.domain: 'domain',
  ListenerRuleMatch.domainSuffix: 'domainSuffix',
  ListenerRuleMatch.ipCidr: 'ipCidr',
};

const _$ListenerRuleActionEnumMap = {
  ListenerRuleAction.proxy: 'proxy',
  ListenerRuleAction.direct: 'direct',
  ListenerRuleAction.reject: 'reject',
};

_CustomListener _$CustomListenerFromJson(Map<String, dynamic> json) =>
    _CustomListener(
      id: json['id'] as String,
      name: json['name'] as String,
      enabled: json['enabled'] as bool? ?? true,
      type:
          $enumDecodeNullable(_$ProxyListenerTypeEnumMap, json['type']) ??
          ProxyListenerType.mixed,
      port: (json['port'] as num).toInt(),
      allowLan: json['allowLan'] as bool? ?? false,
      targetMode:
          $enumDecodeNullable(
            _$ListenerTargetModeEnumMap,
            json['targetMode'],
          ) ??
          ListenerTargetMode.followRules,
      targetProxy: json['targetProxy'] as String?,
      bypassCn: json['bypassCn'] as bool? ?? true,
      rules:
          (json['rules'] as List<dynamic>?)
              ?.map((e) => ListenerPortRule.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$CustomListenerToJson(_CustomListener instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'enabled': instance.enabled,
      'type': _$ProxyListenerTypeEnumMap[instance.type]!,
      'port': instance.port,
      'allowLan': instance.allowLan,
      'targetMode': _$ListenerTargetModeEnumMap[instance.targetMode]!,
      'targetProxy': instance.targetProxy,
      'bypassCn': instance.bypassCn,
      'rules': instance.rules,
    };

const _$ProxyListenerTypeEnumMap = {
  ProxyListenerType.mixed: 'mixed',
  ProxyListenerType.http: 'http',
  ProxyListenerType.socks: 'socks',
};

const _$ListenerTargetModeEnumMap = {
  ListenerTargetMode.followRules: 'followRules',
  ListenerTargetMode.proxy: 'proxy',
  ListenerTargetMode.proxyWithBypass: 'proxyWithBypass',
};

_ListenerStat _$ListenerStatFromJson(Map<String, dynamic> json) =>
    _ListenerStat(
      name: json['name'] as String,
      running: json['running'] as bool? ?? false,
      address: json['address'] as String? ?? '',
      up: (json['up'] as num?)?.toInt() ?? 0,
      down: (json['down'] as num?)?.toInt() ?? 0,
      totalUp: (json['total-up'] as num?)?.toInt() ?? 0,
      totalDown: (json['total-down'] as num?)?.toInt() ?? 0,
      connections: (json['connections'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$ListenerStatToJson(_ListenerStat instance) =>
    <String, dynamic>{
      'name': instance.name,
      'running': instance.running,
      'address': instance.address,
      'up': instance.up,
      'down': instance.down,
      'total-up': instance.totalUp,
      'total-down': instance.totalDown,
      'connections': instance.connections,
    };

_ProcessEntry _$ProcessEntryFromJson(Map<String, dynamic> json) =>
    _ProcessEntry(
      pattern: json['pattern'] as String,
      kind:
          $enumDecodeNullable(_$ProcessMatchKindEnumMap, json['kind']) ??
          ProcessMatchKind.name,
    );

Map<String, dynamic> _$ProcessEntryToJson(_ProcessEntry instance) =>
    <String, dynamic>{
      'pattern': instance.pattern,
      'kind': _$ProcessMatchKindEnumMap[instance.kind]!,
    };

const _$ProcessMatchKindEnumMap = {
  ProcessMatchKind.name: 'name',
  ProcessMatchKind.path: 'path',
};

_ProcessRule _$ProcessRuleFromJson(Map<String, dynamic> json) => _ProcessRule(
  id: json['id'] as String,
  name: json['name'] as String,
  enabled: json['enabled'] as bool? ?? true,
  processes:
      (json['processes'] as List<dynamic>?)
          ?.map((e) => ProcessEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  targetKind:
      $enumDecodeNullable(_$ProcessTargetKindEnumMap, json['targetKind']) ??
      ProcessTargetKind.defaultProxy,
  targetValue: json['targetValue'] as String?,
  onFault:
      $enumDecodeNullable(_$ProcessFaultPolicyEnumMap, json['onFault']) ??
      ProcessFaultPolicy.direct,
  resetOnChange: json['resetOnChange'] as bool? ?? true,
  learnedPaths:
      (json['learnedPaths'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  aiAppId: json['aiAppId'] as String?,
  appTargetKind: json['appTargetKind'] as String?,
  appTargetValue: json['appTargetValue'] as String?,
  appInstallDir: json['appInstallDir'] as String?,
);

Map<String, dynamic> _$ProcessRuleToJson(_ProcessRule instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'enabled': instance.enabled,
      'processes': instance.processes,
      'targetKind': _$ProcessTargetKindEnumMap[instance.targetKind]!,
      'targetValue': instance.targetValue,
      'onFault': _$ProcessFaultPolicyEnumMap[instance.onFault]!,
      'resetOnChange': instance.resetOnChange,
      'learnedPaths': instance.learnedPaths,
      'aiAppId': instance.aiAppId,
      'appTargetKind': instance.appTargetKind,
      'appTargetValue': instance.appTargetValue,
      'appInstallDir': instance.appInstallDir,
    };

const _$ProcessTargetKindEnumMap = {
  ProcessTargetKind.defaultProxy: 'defaultProxy',
  ProcessTargetKind.listener: 'listener',
  ProcessTargetKind.proxy: 'proxy',
  ProcessTargetKind.direct: 'direct',
  ProcessTargetKind.block: 'block',
};

const _$ProcessFaultPolicyEnumMap = {
  ProcessFaultPolicy.direct: 'direct',
  ProcessFaultPolicy.block: 'block',
};

_ProcessRoutingConfig _$ProcessRoutingConfigFromJson(
  Map<String, dynamic> json,
) => _ProcessRoutingConfig(
  enabled: json['enabled'] as bool? ?? false,
  rules:
      (json['rules'] as List<dynamic>?)
          ?.map((e) => ProcessRule.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$ProcessRoutingConfigToJson(
  _ProcessRoutingConfig instance,
) => <String, dynamic>{'enabled': instance.enabled, 'rules': instance.rules};

_RunningProcess _$RunningProcessFromJson(Map<String, dynamic> json) =>
    _RunningProcess(
      pid: (json['pid'] as num).toInt(),
      name: json['name'] as String,
      exePath: json['exePath'] as String,
    );

Map<String, dynamic> _$RunningProcessToJson(_RunningProcess instance) =>
    <String, dynamic>{
      'pid': instance.pid,
      'name': instance.name,
      'exePath': instance.exePath,
    };

_ProcRuleRate _$ProcRuleRateFromJson(Map<String, dynamic> json) =>
    _ProcRuleRate(
      upBps: (json['upBps'] as num?)?.toInt() ?? 0,
      downBps: (json['downBps'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$ProcRuleRateToJson(_ProcRuleRate instance) =>
    <String, dynamic>{'upBps': instance.upBps, 'downBps': instance.downBps};

_ProcFlow _$ProcFlowFromJson(Map<String, dynamic> json) => _ProcFlow(
  pid: (json['pid'] as num).toInt(),
  ruleId: json['rule_id'] as String?,
  exePath: json['exe_path'] as String?,
  host: json['host'] as String,
  port: (json['port'] as num).toInt(),
  udp: json['udp'] as bool? ?? false,
  ageMs: (json['age_ms'] as num?)?.toInt(),
  sent: (json['sent'] as num?)?.toInt() ?? 0,
  received: (json['received'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ProcFlowToJson(_ProcFlow instance) => <String, dynamic>{
  'pid': instance.pid,
  'rule_id': instance.ruleId,
  'exe_path': instance.exePath,
  'host': instance.host,
  'port': instance.port,
  'udp': instance.udp,
  'age_ms': instance.ageMs,
  'sent': instance.sent,
  'received': instance.received,
};

_ProcLearnedPath _$ProcLearnedPathFromJson(Map<String, dynamic> json) =>
    _ProcLearnedPath(
      ruleId: json['rule_id'] as String,
      path: json['path'] as String,
    );

Map<String, dynamic> _$ProcLearnedPathToJson(_ProcLearnedPath instance) =>
    <String, dynamic>{'rule_id': instance.ruleId, 'path': instance.path};

_ProcInterruption _$ProcInterruptionFromJson(Map<String, dynamic> json) =>
    _ProcInterruption(
      atUnix: (json['at_unix'] as num).toInt(),
      reason: json['reason'] as String,
    );

Map<String, dynamic> _$ProcInterruptionToJson(_ProcInterruption instance) =>
    <String, dynamic>{'at_unix': instance.atUnix, 'reason': instance.reason};

_ProcRuleStatus _$ProcRuleStatusFromJson(Map<String, dynamic> json) =>
    _ProcRuleStatus(
      id: json['id'] as String,
      action: json['action'] as String?,
      reason: json['reason'] as String?,
    );

Map<String, dynamic> _$ProcRuleStatusToJson(_ProcRuleStatus instance) =>
    <String, dynamic>{
      'id': instance.id,
      'action': instance.action,
      'reason': instance.reason,
    };

_ProcSvcStatus _$ProcSvcStatusFromJson(Map<String, dynamic> json) =>
    _ProcSvcStatus(
      version: (json['version'] as num).toInt(),
      ownerSid: json['owner_sid'] as String,
      lastInterruption: json['last_interruption'] == null
          ? null
          : ProcInterruption.fromJson(
              json['last_interruption'] as Map<String, dynamic>,
            ),
      truncatedFlows: json['truncated_flows'] as bool? ?? false,
      conflicts:
          (json['conflicts'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      rules:
          (json['rules'] as List<dynamic>?)
              ?.map((e) => ProcRuleStatus.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      learned:
          (json['learned'] as List<dynamic>?)
              ?.map((e) => ProcLearnedPath.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$ProcSvcStatusToJson(_ProcSvcStatus instance) =>
    <String, dynamic>{
      'version': instance.version,
      'owner_sid': instance.ownerSid,
      'last_interruption': instance.lastInterruption,
      'truncated_flows': instance.truncatedFlows,
      'conflicts': instance.conflicts,
      'rules': instance.rules,
      'learned': instance.learned,
    };

_ProcSyncSnapshot _$ProcSyncSnapshotFromJson(Map<String, dynamic> json) =>
    _ProcSyncSnapshot(
      component: json['component'] as String? ?? 'notInstalled',
      componentError: json['componentError'] as String?,
      confirmed: json['confirmed'] as bool? ?? false,
      applyErrors:
          (json['applyErrors'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      status: json['status'] == null
          ? null
          : ProcSvcStatus.fromJson(json['status'] as Map<String, dynamic>),
      flows:
          (json['flows'] as List<dynamic>?)
              ?.map((e) => ProcFlow.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      ruleRates:
          (json['ruleRates'] as Map<String, dynamic>?)?.map(
            (k, e) =>
                MapEntry(k, ProcRuleRate.fromJson(e as Map<String, dynamic>)),
          ) ??
          const {},
      learned:
          (json['learned'] as List<dynamic>?)
              ?.map((e) => ProcLearnedPath.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$ProcSyncSnapshotToJson(_ProcSyncSnapshot instance) =>
    <String, dynamic>{
      'component': instance.component,
      'componentError': instance.componentError,
      'confirmed': instance.confirmed,
      'applyErrors': instance.applyErrors,
      'status': instance.status,
      'flows': instance.flows,
      'ruleRates': instance.ruleRates,
      'learned': instance.learned,
    };

_StorePackageEvent _$StorePackageEventFromJson(Map<String, dynamic> json) =>
    _StorePackageEvent(
      fullName: json['fullName'] as String,
      installedPath: json['installedPath'] as String,
    );

Map<String, dynamic> _$StorePackageEventToJson(_StorePackageEvent instance) =>
    <String, dynamic>{
      'fullName': instance.fullName,
      'installedPath': instance.installedPath,
    };

_AiAppInstallSource _$AiAppInstallSourceFromJson(Map<String, dynamic> json) =>
    _AiAppInstallSource(
      type: json['type'] as String,
      family: json['family'] as String?,
      appId: json['app_id'] as String?,
      path: json['path'] as String?,
    );

Map<String, dynamic> _$AiAppInstallSourceToJson(_AiAppInstallSource instance) =>
    <String, dynamic>{
      'type': instance.type,
      'family': instance.family,
      'app_id': instance.appId,
      'path': instance.path,
    };

_AiAppCatalogEntry _$AiAppCatalogEntryFromJson(
  Map<String, dynamic> json,
) => _AiAppCatalogEntry(
  id: json['id'] as String,
  name: json['name'] as String,
  icon: json['icon'] as String,
  downloadUrl: json['download_url'] as String,
  testUrl: json['test_url'] as String,
  onFault: json['on_fault'] as String? ?? 'Block',
  install:
      (json['install'] as List<dynamic>?)
          ?.map((e) => AiAppInstallSource.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  processes:
      (json['processes'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
);

Map<String, dynamic> _$AiAppCatalogEntryToJson(_AiAppCatalogEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'icon': instance.icon,
      'download_url': instance.downloadUrl,
      'test_url': instance.testUrl,
      'on_fault': instance.onFault,
      'install': instance.install,
      'processes': instance.processes,
    };

_AiAppDetectResult _$AiAppDetectResultFromJson(Map<String, dynamic> json) =>
    _AiAppDetectResult(
      id: json['id'] as String,
      installed: json['installed'] as bool? ?? false,
      running: json['running'] as bool? ?? false,
      targetKind: json['targetKind'] as String?,
      targetValue: json['targetValue'] as String?,
      localIcon: json['localIcon'] as String?,
    );

Map<String, dynamic> _$AiAppDetectResultToJson(_AiAppDetectResult instance) =>
    <String, dynamic>{
      'id': instance.id,
      'installed': instance.installed,
      'running': instance.running,
      'targetKind': instance.targetKind,
      'targetValue': instance.targetValue,
      'localIcon': instance.localIcon,
    };
