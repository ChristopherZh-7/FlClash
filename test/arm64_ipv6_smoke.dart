// Opt-in integration test. Point FLCLASH_UPSTREAM at the port of an existing
// local SOCKS5 app listener. A separate core runs on an unused test port.
// No live profile or subscription data is read or modified.
import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/desktop/launcher.dart';
import 'package:fl_clash/core/desktop/transport.dart';
import 'package:fl_clash/core/desktop/rpc_client.dart';
import 'package:fl_clash/core/method.dart';
import 'package:flutter/widgets.dart';
import 'package:rust_api/rust_api.dart' show RustLib;
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show ExternalLibrary;

void require(bool value, String label) {
  if (!value) throw StateError(label);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final dir = Platform.environment['FLCLASH_TEST_DIR']!;
    await RustLib.init(
      externalLibrary: ExternalLibrary.open('$dir\\rust_api.dll'),
    );
    final upstream = int.parse(Platform.environment['FLCLASH_UPSTREAM']!);
    final testPort = int.parse(
      Platform.environment['FLCLASH_TEST_PORT'] ?? '37998',
    );
    require(
      upstream != testPort && testPort >= 37800 && testPort <= 37999,
      'test port',
    );
    final old = Platform.environment['FLCLASH_OLD_CORE'];
    final updated = Platform.environment['FLCLASH_NEW_CORE']!;
    final addresses = await InternetAddress.lookup(
      'www.microsoft.com',
      type: InternetAddressType.IPv6,
    );
    require(addresses.isNotEmpty, 'AAAA result needed');
    final tests = <String, List<String>>{
      'www.microsoft.com': addresses.take(5).map((a) => a.address).toList(),
    };
    for (final name in ['chatgpt.com', 'auth.openai.com']) {
      final list = await InternetAddress.lookup(
        name,
        type: InternetAddressType.IPv6,
      );
      if (list.isNotEmpty) tests[name] = [list.first.address];
    }
    if (old != null) await probe(old, tests, upstream, testPort, false);
    await probe(updated, tests, upstream, testPort, true);
    print('ALL IPv6 ROUTING CHECKS PASSED');
    exit(0);
  } catch (e, s) {
    print('FAIL $e\n$s');
    exit(1);
  }
}

Future<void> probe(
  String exe,
  Map<String, List<String>> tests,
  int upstream,
  int port,
  bool updated,
) async {
  final label = updated ? 'updated' : 'original';
  final dir = await Directory.current.createTemp('smoke_ipv6_');
  final transport = IpcCoreTransport(address: windowsPipeName + '_' + label);
  final rpc = CoreRpcClient(transport);
  await transport.open();
  final core = await DirectCoreLauncher(
    corePath: exe,
  ).start(sessionId: 'test', address: transport.address);
  final observe = Platform.environment['FLCLASH_OBSERVE'] == '1';
  final loop = InternetAddress.loopbackIPv4;
  final relay = await ServerSocket.bind(loop, 0);
  // Observe only the address type in the local no-auth SOCKS5 request.
  final requests = <int>[];
  relay.listen((client) async {
    Socket? out;
    try {
      final remote = out = await Socket.connect(loop, upstream);
      int offset = 0;
      int addressTypeAt = -1;
      client.listen(
        (data) {
          if (offset <= 1 && offset + data.length > 1) {
            addressTypeAt = 2 + data[1 - offset] + 3;
          }
          if (addressTypeAt >= offset && addressTypeAt < offset + data.length) {
            requests.add(data[addressTypeAt - offset]);
          }
          offset += data.length;
          remote.add(data);
        },
        onError: (_) => remote.destroy(),
        onDone: () => remote.close(),
      );
      remote.listen(
        (data) => client.add(data),
        onDone: () => client.close(),
        onError: (_) => client.destroy(),
      );
    } catch (_) {
      client.destroy();
      out?.destroy();
    }
  });
  try {
    await rpc.invoke(
      method: CoreMethod.coreInit,
      arguments: {'home-dir': dir.path, 'version': 10},
    );
    await File(dir.path + '/config.yaml').writeAsString(
      jsonEncode({
        'ipv6': false,
        'mixed-port': 0,
        'tun': {'enable': false},
        'mode': 'rule',
        'sniffer': {
          'enable': true,
          'parse-pure-ip': false,
          'override-destination': true,
          'force-dns-mapping': true,
          'sniff': {
            'HTTP': {
              'ports': ['80', '443'],
            },
            'TLS': {
              'ports': ['443'],
              'override-destination': true,
            },
          },
        },
        'proxies': [
          {
            'name': 'SelectedNode',
            'type': 'socks5',
            'server': '127.0.0.1',
            'port': observe ? relay.port : upstream,
          },
        ],
        'listeners': [
          {
            'name': hiddenProcessListenerName('ipv6_test'),
            'type': 'socks',
            'listen': '127.0.0.1',
            'port': port,
            'proxy': 'SelectedNode',
          },
        ],
        'rules': ['MATCH,REJECT'],
      }),
    );
    await rpc.invoke(method: CoreMethod.configSetup, arguments: {});
    await rpc.invoke(method: CoreMethod.listenerStart);
    final curl = Platform.environment['SystemRoot']! + r'\System32\curl.exe';
    Future<void> head(String name, String? addr) async {
      requests.clear();
      final v6 = addr != null;
      final r = await Process.run(
        curl,
        [
          '--disable',
          '--silent',
          '--show-error',
          '--head',
          '--output',
          'NUL',
          '--max-time',
          '15',
          '--connect-timeout',
          '6',
          '--proxy',
          'socks5://127.0.0.1:$port',
          if (v6) ...['-6', '--resolve', '$name:443:[$addr]'] else '-4',
          '--write-out',
          '%{http_code} %{time_appconnect} %{time_total}',
          'https://$name/' + (name == 'chatgpt.com' ? 'robots.txt' : ''),
        ],
        environment: {
          'NO_PROXY': '',
          'HTTPS_PROXY': '',
          'HTTP_PROXY': '',
          'ALL_PROXY': '',
        },
      );
      final types = requests.toSet();
      final expected = v6 ? (updated ? 3 : 4) : 1;
      print(
        '$label $name ${v6 ? "IPv6" : "IPv4"} HTTP=' +
            r.stdout.toString() +
            ' native exit=' +
            r.exitCode.toString() +
            ' SOCKS ATYP=' +
            types.toString(),
      );
      require(
        !observe || (types.length == 1 && types.single == expected),
        'wrong SOCKS target type (expected $expected)',
      );
      if (updated || !v6) {
        require(
          r.exitCode == 0 && r.stdout.toString().startsWith('200 '),
          'HTTPS failed: ' + r.stderr.toString(),
        );
      }
    }

    for (final entry in tests.entries) {
      for (final addr in entry.value) {
        await head(entry.key, addr);
      }
      if (entry.key == 'www.microsoft.com') await head(entry.key, null);
    }
  } finally {
    await relay.close();
    await rpc.close();
    await transport.close();
    await core.stop(const Duration(seconds: 3));
  }
}
