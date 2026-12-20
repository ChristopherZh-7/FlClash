import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:fl_clash/models/models.dart';
import 'package:path/path.dart' as p;

import 'listener_config.dart';

/// ProxiFyre owns the local SOCKS connections. Separate inbounds preserve
/// each app's exit choice without relying on that connection's process name.
ProcessRoutingConfig armListenerRules(ProcessRoutingConfig input) =>
    input.copyWith(
      rules: [
        for (final rule in input.rules)
          if (rule.targetKind == ProcessTargetKind.block)
            rule.copyWith(
              targetKind: ProcessTargetKind.proxy,
              targetValue: 'REJECT',
            )
          else
            rule,
      ],
    );

final class AppRoutePlan {
  final Map<String, int> listeners;
  final List<Map<String, Object>> proxies;
  final List<String> excludes;
  AppRoutePlan(this.listeners, this.proxies, this.excludes);

  String get json => jsonEncode({
    'logLevel': 'Info',
    'bypassLan': true,
    'dns': {'mode': 'Direct'},
    'proxies': proxies,
    'excludes': excludes,
  });

  bool accepts(List<ListenerStat> stats) => listeners.entries.every(
    (port) => stats.any(
      (s) =>
          s.name == port.key &&
          s.running &&
          s.address.endsWith(':${port.value}'),
    ),
  );

  factory AppRoutePlan.build({
    required ProcessRoutingConfig routing,
    required List<CustomListener> custom,
    required ListenerYamlPlan yaml,
    required int mixedPort,
  }) {
    final ports = <String, int>{};
    final proxies = <Map<String, Object>>[];
    const reserved = [
      'FlClash.exe',
      'FlClashCore.exe',
      'FlClashHelperService.exe',
      'ProxiFyre.exe',
    ];
    final excludes = [...reserved];
    final seen = <String>{};
    if (routing.enabled) {
      for (final kind in [ProcessMatchKind.path, ProcessMatchKind.name]) {
        for (final rule in routing.rules.where((r) => r.enabled)) {
          final apps = <String>[];
          for (final entry in rule.processes.where((e) => e.kind == kind)) {
            final value = normalizeProcessPattern(entry.pattern);
            // Empty strings mean match-all in ProxiFyre.
            if (value.isEmpty ||
                value.contains(RegExp(r'[*?\x00-\x1f]')) ||
                validateProcessEntry(entry) != null ||
                reserved.any(
                  (s) =>
                      s.toLowerCase() ==
                      basenameOfWindowsPath(value).toLowerCase(),
                ) ||
                !seen.add(value.toLowerCase())) {
              continue;
            }
            apps.add(value);
          }
          if (apps.isEmpty) continue;
          if (rule.targetKind == ProcessTargetKind.direct) {
            excludes.addAll(apps);
            continue;
          }
          final String inbound;
          final int? port;
          if (rule.targetKind == ProcessTargetKind.listener ||
              rule.targetKind == ProcessTargetKind.defaultProxy) {
            final id = rule.targetKind == ProcessTargetKind.listener
                ? rule.targetValue
                : defaultListenerId;
            final target = custom.where((item) => item.id == id).firstOrNull;
            if (id == null ||
                (target == null && id != defaultListenerId) ||
                target?.enabled == false ||
                target?.type == ProxyListenerType.http) {
              throw StateError('请选择已开启的混合端口、SOCKS5 端口或代理节点。');
            }
            inbound = customListenerInboundName(id);
            port = id == defaultListenerId ? mixedPort : target?.port;
          } else {
            inbound = hiddenProcessListenerName(rule.id);
            port = yaml.hiddenRulePorts[rule.id];
          }
          if (port == null || port < 1 || port > 65535) {
            throw StateError('应用没有可用的代理端口，请重新选择节点。');
          }
          ports[inbound] = port;
          proxies.add({
            'appNames': apps,
            'includeChildren': false,
            'socks5ProxyEndpoint': '127.0.0.1:$port',
            'socks5Transport': 'TCP',
            'supportedProtocols': ['TCP', 'UDP'],
            'supportedAddressFamilies': ['IPv4', 'IPv6'],
          });
        }
      }
    }
    return AppRoutePlan(ports, proxies, excludes);
  }
}

/// Keep the console engine scoped to this FlClash instance even on a crash.
final class _EngineJob {
  static final _dll = DynamicLibrary.open('kernel32.dll');
  static final _create = _dll
      .lookupFunction<IntPtr Function(IntPtr, IntPtr), int Function(int, int)>(
        'CreateJobObjectW',
      );
  static final _set = _dll
      .lookupFunction<
        Int32 Function(IntPtr, Int32, Pointer<Void>, Uint32),
        int Function(int, int, Pointer<Void>, int)
      >('SetInformationJobObject');
  static final _open = _dll
      .lookupFunction<
        IntPtr Function(Uint32, Int32, Uint32),
        int Function(int, int, int)
      >('OpenProcess');
  static final _assign = _dll
      .lookupFunction<Int32 Function(IntPtr, IntPtr), int Function(int, int)>(
        'AssignProcessToJobObject',
      );
  static final _close = _dll
      .lookupFunction<Int32 Function(IntPtr), int Function(int)>('CloseHandle');
  final int handle = _create(0, 0);
  _EngineJob(int pid) {
    final info = calloc<Uint32>(
      36,
    ); // JOBOBJECT_EXTENDED_LIMIT_INFORMATION on ARM64
    final child = _open(
      0x101,
      0,
      pid,
    ); // SET_QUOTA | TERMINATE for this child only.
    try {
      info[4] = 0x2000; // JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE
      if (child == 0 ||
          handle == 0 ||
          _set(handle, 9, info.cast(), 144) == 0 ||
          _assign(handle, child) == 0) {
        if (handle != 0) _close(handle);
        throw StateError('无法管理应用接管进程，请退出后重试。');
      }
    } finally {
      if (child != 0) _close(child);
      calloc.free(info);
    }
  }
  void close() => _close(handle);
}

final class ArmAppRouter {
  final Directory directory;
  final void Function(int) onUnexpectedExit;
  ArmAppRouter(this.directory, this.onUnexpectedExit);
  Process? _child;
  _EngineJob? _job;
  String? _active;
  bool get running => _active != null && _child != null;

  Future<void> stop() async {
    final child = _child;
    _child = null;
    _active = null;
    final hadNoJob = _job == null;
    _job?.close();
    _job = null;
    if (child != null) {
      // Closing the job terminates the engine. Kill directly only when attachment failed.
      if (hadNoJob) child.kill();
      await child.exitCode.timeout(const Duration(seconds: 3));
    }
  }

  Future<void> start(AppRoutePlan plan) async {
    if (plan.proxies.isEmpty) {
      await stop();
      return;
    }
    final config = plan.json;
    if (running && _active == config) return;
    await stop();
    final exe = File(p.join(directory.path, 'ProxiFyre.exe'));
    if (!await exe.exists()) throw StateError('未找到 AppRouter，请完整解压后运行。');
    final file = File(p.join(directory.path, 'app-config.json'));
    final temp = File('${file.path}.new');
    await temp.writeAsString(config, flush: true);
    await temp.rename(file.path);
    final child = await Process.start(exe.path, [
      '--allow-not-admin',
    ], workingDirectory: directory.path);
    _child = child;
    final ready = Completer<void>();
    var associations = 0;
    final expected = plan.proxies.fold<int>(
      0,
      (n, row) => n + (row['appNames']! as List).length,
    );
    void fail(String message) {
      if (!ready.isCompleted) ready.completeError(StateError(message));
    }

    try {
      _job = _EngineJob(child.pid);
      child.stdout
          .transform(const Utf8Decoder(allowMalformed: true))
          .transform(const LineSplitter())
          .listen((line) {
            if (line.startsWith('PF|Successfully associated ')) associations++;
            if (line.startsWith('PF|ProxiFyre Service is running')) {
              if (associations != expected) {
                fail('部分应用未关联，请检查规则。');
              } else if (!ready.isCompleted) {
                ready.complete();
              }
            }
          });
      unawaited(child.stderr.drain<void>());
      unawaited(
        child.exitCode.then((code) {
          if (_child != child) return;
          final wasReady = running;
          _child = null;
          _active = null;
          _job?.close();
          _job = null;
          fail('接管引擎退出 ($code)。请检查 ARM64 驱动和 VC++ 运行库。');
          if (wasReady) onUnexpectedExit(code);
        }),
      );
      await ready.future.timeout(
        const Duration(seconds: 12),
        onTimeout: () =>
            throw StateError('接管启动超时，请检查 Windows Packet Filter 驱动。'),
      );
      if (_child != child) throw StateError('接管已停止。');
      _active = config;
    } catch (_) {
      await stop();
      rethrow;
    }
  }
}
