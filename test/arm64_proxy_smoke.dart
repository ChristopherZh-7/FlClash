import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/desktop/launcher.dart';
import 'package:fl_clash/core/desktop/transport.dart';
import 'package:fl_clash/core/desktop/rpc_client.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod/riverpod.dart';
import 'package:rust_api/rust_api.dart' show RustLib;
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show ExternalLibrary;

void check(bool ok, String label) {
  if (!ok) throw StateError(label);
  print('PASS $label');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await runChecks().timeout(const Duration(seconds: 45));
    print('ALL CHECKS PASSED');
    exit(0);
  } catch (e, st) {
    print('FAILED $e\n$st');
    exit(1);
  }
}

Future<void> runChecks() async {
  final install = Platform.environment['FLCLASH_TEST_DIR']!;
  await RustLib.init(
    externalLibrary: ExternalLibrary.open('$install\\rust_api.dll'),
  );
  check(
    system.usesCoreProcessRouting && !system.usesWinDivertProcessRouting,
    'native ARM64 runtime and native bridge',
  );
  final pc = ProviderContainer();
  final keep = pc.listen(configProvider, (_, _) {});
  final action = pc.read(procRouteActionProvider.notifier);
  pc.read(runTimeProvider.notifier).value = 1000;
  action.setMasterEnabled(true);
  check(
    (await action.syncNow()).component == 'running' &&
        !pc.read(patchClashConfigProvider).tun.enable,
    'master enabled, proxy on, TUN off',
  );
  pc
      .read(networkSettingProvider.notifier)
      .update((s) => s.copyWith(systemProxy: false));
  check(
    (await action.syncNow()).component == 'noApps',
    'no implicit catch-all',
  );
  pc
      .read(networkSettingProvider.notifier)
      .update((s) => s.copyWith(systemProxy: true));
  check(
    !pc.read(patchClashConfigProvider).tun.enable &&
        pc.read(networkSettingProvider).systemProxy,
    'proxy action preserves TUN off',
  );
  pc
      .read(patchClashConfigProvider.notifier)
      .update((s) => s.copyWith(mode: Mode.global));
  check(
    (await action.syncNow()).component == 'ruleModeRequired',
    'global mode does not falsely report process routing',
  );
  pc
      .read(patchClashConfigProvider.notifier)
      .update((s) => s.copyWith(mode: Mode.rule));
  final dir = await Directory.current.createTemp('smoke_');
  final transport = IpcCoreTransport(address: windowsPipeName);
  final rpc = CoreRpcClient(transport);
  await transport.open();
  final core = await DirectCoreLauncher(
    corePath: '$install\\FlClashCore.exe',
  ).start(sessionId: 'test', address: transport.address);
  final origin = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  bool connectedToNode = false;
  origin.listen((client) async {
    var incoming = '';
    await for (final chunk in client) {
      incoming += ascii.decode(chunk);
      if (!incoming.contains('\r\n\r\n')) continue;
      if (incoming.startsWith('CONNECT example.invalid:80 ')) {
        connectedToNode = true;
        client.write('HTTP/1.1 200 Connection established\r\n\r\n');
        incoming = '';
        await client.flush();
        continue;
      }
      if (incoming.startsWith('GET ')) {
        client.write(
          'HTTP/1.1 200 OK\r\nContent-Length: 10\r\nConnection: close\r\n\r\nflclash-ok',
        );
      }
      await client.close();
      break;
    }
  });
  try {
    await rpc.invoke(
      method: CoreMethod.coreInit,
      arguments: {'home-dir': dir.path, 'version': 10},
    );
    final temp = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = temp.port;
    await temp.close();
    final curl = Platform.environment['SystemRoot']! + r'\System32\curl.exe';
    for (final (pattern, kind, allow) in [
      ('other.exe', ProcessMatchKind.name, false),
      ('curl.exe', ProcessMatchKind.name, true),
      (curl, ProcessMatchKind.path, true),
      ('CURL.EXE', ProcessMatchKind.name, true),
    ]) {
      action.saveProcessRule(
        ProcessRule(
          id: 'test',
          name: 'test',
          processes: [ProcessEntry(pattern: pattern, kind: kind)],
          targetKind: ProcessTargetKind.direct,
        ),
      );
      final rules = buildCoreProcessRules(
        processRouting: pc.read(processRoutingSettingProvider),
        customListeners: [],
      );
      final params = pc.read(updateParamsProvider);
      check(
        params.findProcessMode == FindProcessMode.always && !params.tun.enable,
        'live settings use process lookup with TUN off',
      );

      await File('${dir.path}/config.yaml').writeAsString(
        jsonEncode({
          'mixed-port': port,
          'mode': 'rule',
          'find-process-mode': params.findProcessMode.name,
          'tun': {'enable': false},
          'rules': [...rules, 'MATCH,REJECT'],
        }),
      );
      await rpc.invoke(method: CoreMethod.configSetup, arguments: {});
      await rpc.invoke(method: CoreMethod.listenerStart);
      final r = await Process.run(
        curl,
        [
          '--silent',
          '--fail',
          '--max-time',
          '4',
          '--proxy',
          'http://127.0.0.1:$port',
          'http://127.0.0.1:${origin.port}/',
        ],
        environment: {'NO_PROXY': ''},
      );
      print('rules $rules, curl exit ${r.exitCode}');
      check(
        allow ? r.exitCode == 0 && r.stdout == 'flclash-ok' : r.exitCode != 0,
        '$kind $pattern allowed=$allow',
      );
    }
    // A local mock upstream is the only route to the reserved example.invalid name.
    action.saveProcessRule(
      const ProcessRule(
        id: 'test',
        name: 'test',
        processes: [ProcessEntry(pattern: 'curl.exe')],
        targetKind: ProcessTargetKind.proxy,
        targetValue: 'SelectedNode',
      ),
    );
    final routing = pc.read(processRoutingSettingProvider);
    final yaml = buildListenerYamlPlan(
      customListeners: [],
      processRouting: armListenerRules(routing),
      armRouting: true,
      validOutbounds: {'SelectedNode'},
      // Leave the running app's first dedicated ports alone.
      reservedPorts: {for (var p = 37800; p < 37999; p++) p},
    );
    final plan = AppRoutePlan.build(
      routing: routing,
      custom: [],
      yaml: yaml,
      mixedPort: port,
    );
    check(
      plan.proxies.single['socks5ProxyEndpoint'] == '127.0.0.1:37999',
      'isolated SOCKS5 entry',
    );

    await File('${dir.path}/config.yaml').writeAsString(
      jsonEncode({
        'mixed-port': port,
        'mode': 'rule',
        'find-process-mode': 'always',
        'tun': {'enable': false},
        'proxies': [
          {
            'name': 'SelectedNode',
            'type': 'http',
            'server': '127.0.0.1',
            'port': origin.port,
          },
        ],
        'listeners': yaml.listeners,
        'rules': ['MATCH,REJECT'],
      }),
    );
    await rpc.invoke(method: CoreMethod.configSetup, arguments: {});
    await rpc.invoke(method: CoreMethod.listenerStart);
    final raw = await rpc.invoke(method: CoreMethod.listenerStats) as Map;
    final stats = raw.values
        .map((s) => ListenerStat.fromJson(Map<String, Object?>.from(s as Map)))
        .toList();
    check(plan.accepts(stats), 'dedicated port is owned by the running core');
    final result = await Process.run(
      curl,
      [
        '--silent',
        '--fail',
        '--max-time',
        '5',
        '--proxy',
        'socks5h://127.0.0.1:37999',
        'http://example.invalid/',
      ],
      environment: {'NO_PROXY': ''},
    );
    check(
      connectedToNode && result.exitCode == 0 && result.stdout == 'flclash-ok',
      'dedicated SOCKS inbound uses the selected HTTP upstream with TUN off despite MATCH,REJECT',
    );
  } finally {
    await origin.close();
    await rpc.close();
    await transport.close();
    await core.stop(const Duration(seconds: 3));
    keep.close();
    pc.dispose();
  }
}
