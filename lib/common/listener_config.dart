import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';

const hiddenProcessPortStart = 37800;
const hiddenProcessPortEnd = 37999;

const defaultListenerId = '__default__';

bool isDefaultListenerId(String id) => id == defaultListenerId;

String customListenerInboundName(String id) =>
    id == defaultListenerId ? defaultListenerId : 'fl_listener_$id';

String hiddenProcessListenerName(String ruleId) => 'fl_proc_$ruleId';

String customListenerSubRuleName(String id) => '__fl_listener_$id';

CustomListener resolveDefaultListener({
  required List<CustomListener> customListeners,
  required int mixedPort,
  required bool allowLan,
  required String defaultName,
}) {
  final stored = customListeners
      .where((item) => item.id == defaultListenerId)
      .firstOrNull;
  if (stored != null) {
    return stored.copyWith(
      name: stored.name.trim().isEmpty ? defaultName : stored.name,
      port: mixedPort > 0 ? mixedPort : stored.port,
      allowLan: allowLan,
    );
  }
  return CustomListener(
    id: defaultListenerId,
    name: defaultName,
    type: ProxyListenerType.mixed,
    port: mixedPort > 0 ? mixedPort : 7890,
    allowLan: allowLan,
    enabled: true,
    targetMode: ListenerTargetMode.followRules,
  );
}

List<CustomListener> extraCustomListeners(
  List<CustomListener> customListeners,
) => [
  for (final item in customListeners)
    if (item.id != defaultListenerId) item,
];

List<CustomListener> allEffectiveListeners({
  required List<CustomListener> customListeners,
  required int mixedPort,
  required bool allowLan,
  required String defaultName,
}) => [
  resolveDefaultListener(
    customListeners: customListeners,
    mixedPort: mixedPort,
    allowLan: allowLan,
    defaultName: defaultName,
  ),
  ...extraCustomListeners(customListeners),
];

bool usesNativeMixedPort(CustomListener defaultListener) =>
    defaultListener.enabled &&
    defaultListener.type == ProxyListenerType.mixed &&
    defaultListener.targetMode == ListenerTargetMode.followRules;

String ruleIdOfSpec(String specId) {
  final idx = specId.lastIndexOf('#');
  return idx < 0 ? specId : specId.substring(0, idx);
}

String normalizeProcessPattern(String raw) {
  var value = raw.trim();
  while (value.length >= 2 &&
      ((value.startsWith('"') && value.endsWith('"')) ||
          (value.startsWith("'") && value.endsWith("'")))) {
    value = value.substring(1, value.length - 1).trim();
  }
  return value.replaceAll('/', r'\');
}

String normalizeProcessInput(String raw, ProcessMatchKind kind) {
  final normalized = normalizeProcessPattern(raw);
  if (normalized.isEmpty) {
    return normalized;
  }
  if (kind == ProcessMatchKind.name &&
      isProcessNamePattern(normalized) &&
      !normalized.contains('.')) {
    return '$normalized.exe';
  }
  return normalized;
}

bool isProcessNamePattern(String value) =>
    !value.contains(r'\') && !value.contains('/') && !value.contains(':');

String basenameOfWindowsPath(String path) {
  final normalized = normalizeProcessPattern(path);
  final idx = normalized.lastIndexOf(r'\');
  return idx < 0 ? normalized : normalized.substring(idx + 1);
}

String? validateExePath(String raw) {
  final p = normalizeProcessPattern(raw);
  if (p.isEmpty) {
    return 'Path cannot be empty';
  }
  if (p.contains(',') || p.contains(';')) {
    return 'Path cannot contain "," or ";"';
  }
  if (p.startsWith(r'\\')) {
    return 'UNC and device paths are not supported';
  }
  if (p.length < 4 ||
      !RegExp(r'^[A-Za-z]:\\').hasMatch(p) ||
      p.substring(3).trim().isEmpty) {
    return r'Must be an absolute local path (e.g. C:\...)';
  }
  if (!p.toLowerCase().endsWith('.exe')) {
    return 'Must end with .exe';
  }
  return null;
}

String? validateProcessName(String raw) {
  final p = raw.trim();
  if (p.isEmpty) {
    return 'Process name cannot be empty';
  }
  if (!isProcessNamePattern(p)) {
    return 'Process name cannot contain a path';
  }
  if (RegExp(r'[,;*?"]').hasMatch(p)) {
    return 'Process name contains unsupported characters';
  }
  if (!p.toLowerCase().endsWith('.exe') || p.length <= 4) {
    return 'Must end with .exe';
  }
  return null;
}

String? validateProcessEntry(ProcessEntry entry) {
  return switch (entry.kind) {
    ProcessMatchKind.name => validateProcessName(entry.pattern),
    ProcessMatchKind.path => validateExePath(entry.pattern),
  };
}

bool isValidGuardPath(String processName, String rawPath) {
  final path = normalizeProcessPattern(rawPath);
  if (validateExePath(path) != null) {
    return false;
  }
  return basenameOfWindowsPath(path).toLowerCase() ==
      processName.trim().toLowerCase();
}

String? validateCustomListener(
  CustomListener candidate, {
  required List<CustomListener> existing,
  required Set<int> corePorts,
}) {
  if (candidate.name.trim().isEmpty) {
    return 'Listener name cannot be empty';
  }
  if (candidate.port < 1 || candidate.port > 65535) {
    return 'Port must be between 1 and 65535';
  }
  if (candidate.port >= hiddenProcessPortStart &&
      candidate.port <= hiddenProcessPortEnd) {
    return 'Ports $hiddenProcessPortStart-$hiddenProcessPortEnd are reserved';
  }
  if (corePorts.contains(candidate.port)) {
    return 'Port ${candidate.port} is already used by FlClash';
  }
  for (final other in existing) {
    if (other.id == candidate.id) {
      continue;
    }
    if (other.port == candidate.port) {
      return 'Port ${candidate.port} is already used by ${other.name}';
    }
  }
  if (candidate.targetMode != ListenerTargetMode.followRules &&
      (candidate.targetProxy == null ||
          candidate.targetProxy!.trim().isEmpty)) {
    return 'Select a proxy or group for this listener';
  }
  return null;
}

bool _isUsableOutbound(String? name, Set<String>? validOutbounds) {
  if (name == null || name.trim().isEmpty) {
    return false;
  }
  if (validOutbounds == null) {
    return true;
  }
  return RuleTarget.ruleTargets.contains(name) || validOutbounds.contains(name);
}

List<String> _buildCustomPortRules(
  List<ListenerPortRule> rules,
  String proxyTarget,
) {
  final out = <String>[];
  for (final rule in rules) {
    final value = rule.value.trim();
    if (value.isEmpty) {
      continue;
    }
    final target = switch (rule.action) {
      ListenerRuleAction.proxy => proxyTarget,
      ListenerRuleAction.direct => RuleTarget.DIRECT.value,
      ListenerRuleAction.reject => RuleTarget.REJECT.value,
    };
    final suffix = rule.match == ListenerRuleMatch.ipCidr ? ',no-resolve' : '';
    out.add('${rule.match.clashType},$value,$target$suffix');
  }
  return out;
}

List<Map<String, String>> _parseAuthenticationUsers(
  List<String> authentication,
) {
  final out = <Map<String, String>>[];
  for (final cred in authentication) {
    final idx = cred.indexOf(':');
    if (idx <= 0) {
      continue;
    }
    out.add({
      'username': cred.substring(0, idx),
      'password': cred.substring(idx + 1),
    });
  }
  return out;
}

ListenerYamlPlan buildListenerYamlPlan({
  required List<CustomListener> customListeners,
  required ProcessRoutingConfig processRouting,
  Set<int> reservedPorts = const {},
  Set<String>? validOutbounds,
  bool armRouting = false,
  int defaultMixedPort = 0,
  bool defaultAllowLan = false,
  List<String> authentication = const [],
}) {
  final defaultOverride = customListeners
      .where((item) => item.id == defaultListenerId)
      .firstOrNull;
  final effectiveDefault = defaultOverride?.copyWith(
    port: defaultMixedPort > 0 ? defaultMixedPort : defaultOverride.port,
    allowLan: defaultAllowLan,
  );
  final overrideMixedPortToZero =
      effectiveDefault != null && !usesNativeMixedPort(effectiveDefault);

  final usedPorts = <int>{...reservedPorts};
  if (overrideMixedPortToZero && defaultMixedPort > 0) {
    usedPorts.remove(defaultMixedPort);
  }
  final listeners = <Map<String, dynamic>>[];
  final subRules = <String, List<String>>{};
  final hiddenRulePorts = <String, int>{};
  final authUsers = _parseAuthenticationUsers(authentication);

  void appendListener(CustomListener item, {required bool attachUsers}) {
    if (!item.enabled || item.port <= 0 || item.port > 65535) {
      return;
    }
    if (!usedPorts.add(item.port)) {
      return;
    }
    final entry = <String, dynamic>{
      'name': customListenerInboundName(item.id),
      'type': item.type.value,
      'port': item.port,
      'listen': item.allowLan ? '0.0.0.0' : '127.0.0.1',
      'udp': true,
      if (attachUsers && authUsers.isNotEmpty) 'users': authUsers,
    };
    final targetProxy = item.targetProxy?.trim();
    final hasValidProxy = _isUsableOutbound(targetProxy, validOutbounds);
    switch (item.targetMode) {
      case ListenerTargetMode.followRules:
        break;
      case ListenerTargetMode.proxy:
        if (hasValidProxy) {
          final customRules = _buildCustomPortRules(item.rules, targetProxy!);
          if (customRules.isEmpty) {
            entry['proxy'] = targetProxy;
          } else {
            final subName = customListenerSubRuleName(item.id);
            entry['rule'] = subName;
            subRules[subName] = [...customRules, 'MATCH,$targetProxy'];
          }
        }
      case ListenerTargetMode.proxyWithBypass:
        if (hasValidProxy) {
          final subName = customListenerSubRuleName(item.id);
          final customRules = _buildCustomPortRules(item.rules, targetProxy!);
          entry['rule'] = subName;
          subRules[subName] = [
            ...customRules,
            'GEOSITE,private,DIRECT',
            if (item.bypassCn) 'GEOSITE,cn,DIRECT',
            'GEOIP,private,DIRECT,no-resolve',
            if (item.bypassCn) 'GEOIP,CN,DIRECT,no-resolve',
            'MATCH,$targetProxy',
          ];
        }
    }
    listeners.add(entry);
  }

  if (effectiveDefault != null &&
      effectiveDefault.enabled &&
      overrideMixedPortToZero) {
    appendListener(effectiveDefault, attachUsers: true);
  }

  for (final item in customListeners) {
    if (item.id == defaultListenerId) {
      continue;
    }
    appendListener(item, attachUsers: false);
  }

  if (processRouting.enabled) {
    var nextPort = hiddenProcessPortStart;
    for (final rule in processRouting.rules) {
      if (!rule.enabled || rule.targetKind != ProcessTargetKind.proxy) {
        continue;
      }
      final targetProxy = rule.targetValue?.trim();
      if (targetProxy == null || targetProxy.isEmpty) {
        continue;
      }
      while (nextPort <= hiddenProcessPortEnd && usedPorts.contains(nextPort)) {
        nextPort++;
      }
      if (nextPort > hiddenProcessPortEnd) {
        break;
      }
      final port = nextPort++;
      usedPorts.add(port);
      hiddenRulePorts[rule.id] = port;
      final hasValidProxy = _isUsableOutbound(targetProxy, validOutbounds);
      // Preserve port allocation when an exit disappears, but never fall back to profile rules.
      if (armRouting && !hasValidProxy) continue;
      listeners.add(<String, dynamic>{
        'name': hiddenProcessListenerName(rule.id),
        'type': 'socks',
        'port': port,
        'listen': '127.0.0.1',
        'udp': true,
        if (hasValidProxy) 'proxy': targetProxy,
      });
    }
  }

  return ListenerYamlPlan(
    listeners: listeners,
    subRules: subRules,
    hiddenRulePorts: hiddenRulePorts,
    overrideMixedPortToZero: overrideMixedPortToZero,
  );
}

/// Generates top-priority Mihomo `PROCESS-PATH` / `PROCESS-NAME` / `SUB-RULE`
/// rules for ARM64. Both proxy listeners and TUN feed the same rule engine.
///
/// Path entries are emitted before Name entries to match WinDivert specificity.
List<String> buildCoreProcessRules({
  required ProcessRoutingConfig processRouting,
  required List<CustomListener> customListeners,
  Set<String>? validOutbounds,
  Set<String> availableSubRules = const {},
}) {
  if (!processRouting.enabled) {
    return const [];
  }
  final listenerById = {for (final item in customListeners) item.id: item};
  final pathRules = <String>[];
  final nameRules = <String>[];
  final seen = <String>{};

  for (final rule in processRouting.rules) {
    if (!rule.enabled) {
      continue;
    }
    String? directTarget;
    String? subRuleName;
    switch (rule.targetKind) {
      case ProcessTargetKind.defaultProxy:
        continue;
      case ProcessTargetKind.direct:
        directTarget = 'DIRECT';
      case ProcessTargetKind.block:
        directTarget = 'REJECT';
      case ProcessTargetKind.proxy:
        final proxy = rule.targetValue?.trim();
        if (!_isUsableOutbound(proxy, validOutbounds)) {
          continue;
        }
        directTarget = proxy;
      case ProcessTargetKind.listener:
        final listener = listenerById[rule.targetValue];
        if (listener == null) {
          continue;
        }
        final proxy = listener.targetProxy?.trim();
        if (listener.targetMode == ListenerTargetMode.followRules ||
            !_isUsableOutbound(proxy, validOutbounds)) {
          continue;
        }
        directTarget = proxy;
        final candidateSub = customListenerSubRuleName(listener.id);
        if (availableSubRules.contains(candidateSub)) {
          subRuleName = candidateSub;
        }
    }

    for (final entry in rule.processes) {
      final pattern = normalizeProcessPattern(entry.pattern);
      if (pattern.isEmpty || pattern.contains(',')) {
        continue;
      }
      final key = '${entry.kind.name}:${pattern.toLowerCase()}';
      if (!seen.add(key)) {
        continue;
      }
      final ruleType = entry.kind == ProcessMatchKind.path
          ? 'PROCESS-PATH'
          : 'PROCESS-NAME';
      final canUseSubRule =
          subRuleName != null &&
          !pattern.contains('(') &&
          !pattern.contains(')');
      final line = canUseSubRule
          ? 'SUB-RULE,($ruleType,$pattern),$subRuleName'
          : '$ruleType,$pattern,$directTarget';
      if (entry.kind == ProcessMatchKind.path) {
        pathRules.add(line);
      } else {
        nameRules.add(line);
      }
    }
  }

  return [...pathRules, ...nameRules];
}

int? resolveEffectiveSystemProxyPort({
  required int mixedPort,
  required List<CustomListener> customListeners,
  required String? systemProxyListenerId,
}) {
  if (systemProxyListenerId == null ||
      systemProxyListenerId.isEmpty ||
      systemProxyListenerId == defaultListenerId) {
    final defaultOverride = customListeners
        .where((item) => item.id == defaultListenerId)
        .firstOrNull;
    if (defaultOverride != null &&
        (!defaultOverride.enabled ||
            defaultOverride.type != ProxyListenerType.mixed)) {
      return null;
    }
    return mixedPort;
  }
  for (final item in customListeners) {
    if (item.id == systemProxyListenerId &&
        item.enabled &&
        item.type == ProxyListenerType.mixed &&
        item.port > 0) {
      return item.port;
    }
  }
  final defaultOverride = customListeners
      .where((item) => item.id == defaultListenerId)
      .firstOrNull;
  if (defaultOverride != null &&
      (!defaultOverride.enabled ||
          defaultOverride.type != ProxyListenerType.mixed)) {
    return null;
  }
  return mixedPort;
}

Map<String, dynamic> buildDesiredProcState({
  required ProcessRoutingConfig processRouting,
  required List<CustomListener> customListeners,
  required Map<String, int> hiddenRulePorts,
  required int mixedPort,
  required bool coreRunning,
  String? authUsername,
  String? authPassword,
  List<RunningProcess> runningProcesses = const [],
}) {
  if (!processRouting.enabled) {
    return {'rules': <Map<String, dynamic>>[], 'routa_pid': 0};
  }
  final listenersById = {for (final item in customListeners) item.id: item};
  final pathSpecs = <Map<String, dynamic>>[];
  final nameSpecs = <Map<String, dynamic>>[];

  for (final rule in processRouting.rules) {
    if (!rule.enabled || rule.processes.isEmpty) {
      continue;
    }
    final faultAction = rule.onFault == ProcessFaultPolicy.block
        ? 'Block'
        : 'Direct';
    final Object action = switch (rule.targetKind) {
      ProcessTargetKind.direct => 'Direct',
      ProcessTargetKind.block => 'Block',
      ProcessTargetKind.defaultProxy =>
        coreRunning && mixedPort > 0
            ? {
                'Proxy': {
                  'kind': 'Socks5',
                  'host': '127.0.0.1',
                  'port': mixedPort,
                  'username': authUsername != null && authUsername.isNotEmpty
                      ? authUsername
                      : null,
                  'password': authUsername != null && authUsername.isNotEmpty
                      ? authPassword
                      : null,
                },
              }
            : faultAction,
      ProcessTargetKind.listener => () {
        final target = listenersById[rule.targetValue];
        if (!coreRunning || target == null || !target.enabled) {
          return faultAction;
        }
        return {
          'Proxy': {
            'kind': target.type == ProxyListenerType.http ? 'Http' : 'Socks5',
            'host': '127.0.0.1',
            'port': target.port,
            'username': null,
            'password': null,
          },
        };
      }(),
      ProcessTargetKind.proxy => () {
        final port = hiddenRulePorts[rule.id];
        if (!coreRunning || port == null) {
          return faultAction;
        }
        return {
          'Proxy': {
            'kind': 'Socks5',
            'host': '127.0.0.1',
            'port': port,
            'username': null,
            'password': null,
          },
        };
      }(),
    };

    final needsGuard =
        rule.onFault == ProcessFaultPolicy.block ||
        rule.targetKind == ProcessTargetKind.block;

    for (var i = 0; i < rule.processes.length; i++) {
      final entry = rule.processes[i];
      if (validateProcessEntry(entry) != null) {
        continue;
      }
      final normalized = normalizeProcessPattern(entry.pattern);
      final guardPaths = <String>[];
      if (entry.kind == ProcessMatchKind.name && needsGuard) {
        final seen = <String>{};
        void addGuard(String rawPath) {
          final candidate = normalizeProcessPattern(rawPath);
          if (isValidGuardPath(normalized, candidate) &&
              seen.add(candidate.toLowerCase())) {
            guardPaths.add(candidate);
          }
        }

        for (final path in rule.learnedPaths) {
          addGuard(path);
        }
        for (final proc in runningProcesses) {
          if (proc.name.toLowerCase() == normalized.toLowerCase()) {
            addGuard(proc.exePath);
          }
        }
      }

      final spec = <String, dynamic>{
        'id': '${rule.id}#$i',
        'exe_path': normalized,
        'kind': entry.kind == ProcessMatchKind.path ? 'Path' : 'Name',
        'guard_paths': guardPaths,
        'action': action,
        'on_fault': faultAction,
        'reset_on_change': rule.resetOnChange,
      };
      if (entry.kind == ProcessMatchKind.path) {
        pathSpecs.add(spec);
      } else {
        nameSpecs.add(spec);
      }
    }
  }

  return {
    'rules': [...pathSpecs, ...nameSpecs],
    'routa_pid': 0,
  };
}

ProcessRoutingConfig mergeLearnedPaths(
  ProcessRoutingConfig config,
  List<ProcLearnedPath> learned,
) {
  if (learned.isEmpty) {
    return config;
  }
  final additionsByRule = <String, List<String>>{};
  for (final item in learned) {
    final ruleId = ruleIdOfSpec(item.ruleId);
    final normalized = normalizeProcessPattern(item.path);
    if (validateExePath(normalized) != null) {
      continue;
    }
    additionsByRule.putIfAbsent(ruleId, () => []).add(normalized);
  }
  if (additionsByRule.isEmpty) {
    return config;
  }

  var changed = false;
  final nextRules = [
    for (final rule in config.rules)
      () {
        final additions = additionsByRule[rule.id];
        if (additions == null || additions.isEmpty) {
          return rule;
        }
        final namePatterns = {
          for (final entry in rule.processes)
            if (entry.kind == ProcessMatchKind.name)
              entry.pattern.trim().toLowerCase(),
        };
        final existing = {for (final p in rule.learnedPaths) p.toLowerCase()};
        final nextLearned = [...rule.learnedPaths];
        for (final candidate in additions) {
          final base = basenameOfWindowsPath(candidate).toLowerCase();
          if (namePatterns.contains(base) &&
              existing.add(candidate.toLowerCase())) {
            nextLearned.add(candidate);
            changed = true;
          }
        }
        return nextLearned.length == rule.learnedPaths.length
            ? rule
            : rule.copyWith(learnedPaths: nextLearned);
      }(),
  ];
  return changed ? config.copyWith(rules: nextRules) : config;
}

String? extractWindowsAppsFamilyKey(String fullName) {
  final parts = fullName.trim().split('_');
  if (parts.length < 2) {
    return null;
  }
  final name = parts.first;
  final publisherId = parts.last;
  if (name.isEmpty || publisherId.isEmpty) {
    return null;
  }
  return '${name.toLowerCase()}_${publisherId.toLowerCase()}';
}

({String familyKey, String rest})? _splitWindowsAppsPath(String rawPath) {
  final normalized = normalizeProcessPattern(rawPath);
  const marker = r'\windowsapps\';
  final lower = normalized.toLowerCase();
  final idx = lower.indexOf(marker);
  if (idx < 0) {
    return null;
  }
  final after = normalized.substring(idx + marker.length);
  final slash = after.indexOf(r'\');
  if (slash <= 0 || slash >= after.length - 1) {
    return null;
  }
  final folder = after.substring(0, slash);
  final rest = after.substring(slash + 1);
  final key = extractWindowsAppsFamilyKey(folder);
  if (key == null) {
    return null;
  }
  return (familyKey: key, rest: rest);
}

ProcessRoutingConfig remapStoreLearnedPaths(
  ProcessRoutingConfig config,
  List<StorePackageEvent> events,
) {
  if (events.isEmpty) {
    return config;
  }
  final installByKey = <String, String>{};
  for (final event in events) {
    final key = extractWindowsAppsFamilyKey(event.fullName);
    final root = normalizeProcessPattern(
      event.installedPath,
    ).replaceFirst(RegExp(r'\\+$'), '');
    if (key != null && root.isNotEmpty) {
      installByKey[key] = root;
    }
  }
  if (installByKey.isEmpty) {
    return config;
  }

  var changed = false;
  final nextRules = [
    for (final rule in config.rules)
      () {
        final seen = {for (final p in rule.learnedPaths) p.toLowerCase()};
        final updated = <String>[];
        var ruleChanged = false;
        for (final path in rule.learnedPaths) {
          final split = _splitWindowsAppsPath(path);
          final newRoot = split == null ? null : installByKey[split.familyKey];
          if (newRoot != null) {
            final remapped = '$newRoot\\${split!.rest}';
            if (remapped.toLowerCase() != path.toLowerCase()) {
              ruleChanged = true;
              if (seen.add(remapped.toLowerCase())) {
                updated.add(remapped);
              }
              continue;
            }
          }
          updated.add(path);
        }
        if (ruleChanged) {
          changed = true;
          return rule.copyWith(learnedPaths: updated);
        }
        return rule;
      }(),
  ];
  return changed ? config.copyWith(rules: nextRules) : config;
}

List<ProcessRule> findAiAppConflicts(
  List<ProcessRule> rules,
  AiAppCatalogEntry app,
) {
  final targetNames = {
    for (final name in app.processes) name.trim().toLowerCase(),
  };
  return [
    for (final rule in rules)
      if (rule.enabled &&
          rule.aiAppId != app.id &&
          rule.processes.any(
            (entry) => targetNames.contains(
              basenameOfWindowsPath(entry.pattern).toLowerCase(),
            ),
          ))
        rule,
  ];
}

bool hasEnabledListenerOrProcessProxyTarget({
  required List<CustomListener> customListeners,
  required ProcessRoutingConfig processRouting,
}) {
  if (customListeners.any(
    (item) =>
        item.enabled &&
        item.targetMode != ListenerTargetMode.followRules &&
        (item.targetProxy?.trim().isNotEmpty ?? false),
  )) {
    return true;
  }
  if (!processRouting.enabled) {
    return false;
  }
  return processRouting.rules.any(
    (rule) =>
        rule.enabled &&
        rule.targetKind == ProcessTargetKind.proxy &&
        (rule.targetValue?.trim().isNotEmpty ?? false),
  );
}
