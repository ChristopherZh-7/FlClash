import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

class _FakeProcRouteBridge implements ProcRouteBridge {
  Map<String, dynamic>? lastDesired;
  bool lastRetry = false;
  bool goodbyeCalled = false;
  List<StorePackageEvent> pendingStoreEvents = [];
  ProcSyncSnapshot nextSnapshot = const ProcSyncSnapshot(
    component: 'running',
    confirmed: true,
  );
  List<AiAppDetectResult> detectResults = const [];
  String? launchedTarget;

  @override
  Future<void> cleanupFilters() async {}

  @override
  Future<List<AiAppDetectResult>> detectAiApps(
    List<AiAppCatalogEntry> catalog,
  ) async => detectResults;

  @override
  Future<bool> goodbye() async {
    goodbyeCalled = true;
    return true;
  }

  @override
  Future<String> launchAiApp({
    required List<String> processes,
    required String targetKind,
    required String targetValue,
  }) async {
    launchedTarget = '$targetKind:$targetValue';
    return 'launched';
  }

  @override
  Future<List<RunningProcess>> listProcesses() async => const [
    RunningProcess(
      pid: 42,
      name: 'ChatGPT.exe',
      exePath: r'C:\Apps\ChatGPT.exe',
    ),
  ];

  @override
  Future<List<StorePackageEvent>> pollStoreEvents() async {
    final out = [...pendingStoreEvents];
    pendingStoreEvents = [];
    return out;
  }

  @override
  Future<void> serviceCommand(String action) async {}

  @override
  Future<ProcSyncSnapshot> sync({
    required Map<String, dynamic> desired,
    required bool retry,
    required bool fetchFlows,
  }) async {
    lastDesired = desired;
    lastRetry = retry;
    return nextSnapshot;
  }
}

void main() {
  late _FakeProcRouteBridge bridge;
  late ProviderContainer container;

  setUp(() {
    bridge = _FakeProcRouteBridge();
    container = ProviderContainer(
      overrides: [procRouteBridgeProvider.overrideWithValue(bridge)],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('custom listener CRUD and system proxy listener port override', () {
    final action = container.read(procRouteActionProvider.notifier);
    const l1 = CustomListener(
      id: 'l1',
      name: 'SG Mixed',
      port: 7881,
      type: ProxyListenerType.mixed,
      targetMode: ListenerTargetMode.proxy,
      targetProxy: 'SG 01',
    );
    action.saveListener(l1);
    expect(container.read(customListenersProvider), [l1]);

    action.toggleSystemProxyForListener('l1');
    expect(container.read(systemProxyListenerIdProvider), 'l1');
    expect(container.read(networkSettingProvider).systemProxy, isTrue);
    expect(container.read(proxyStateProvider).port, 7881);

    action.toggleSystemProxyForListener('l1');
    expect(container.read(systemProxyListenerIdProvider), isNull);
    expect(container.read(networkSettingProvider).systemProxy, isFalse);

    action.toggleSystemProxyForListener('l1');
    action.deleteListener('l1');
    expect(container.read(customListenersProvider), isEmpty);
    expect(container.read(systemProxyListenerIdProvider), isNull);
  });

  test(
    'process routing sync merges learned paths and remaps store updates',
    () async {
      final action = container.read(procRouteActionProvider.notifier);
      action.saveProcessRule(
        const ProcessRule(
          id: 'r1',
          name: 'Claude',
          processes: [
            ProcessEntry(pattern: 'claude.exe', kind: ProcessMatchKind.name),
          ],
          targetKind: ProcessTargetKind.proxy,
          targetValue: 'US 01',
          onFault: ProcessFaultPolicy.block,
          learnedPaths: [
            r'C:\Program Files\WindowsApps\Claude_1.0_x64__pzs8sxrjxfjjc\claude.exe',
          ],
        ),
      );
      action.setMasterEnabled(true);

      bridge.pendingStoreEvents = const [
        StorePackageEvent(
          fullName: 'Claude_2.0_x64__pzs8sxrjxfjjc',
          installedPath:
              r'C:\Program Files\WindowsApps\Claude_2.0_x64__pzs8sxrjxfjjc',
        ),
      ];
      bridge.nextSnapshot = const ProcSyncSnapshot(
        component: 'running',
        confirmed: true,
        learned: [
          ProcLearnedPath(ruleId: 'r1#0', path: r'D:\Extra\claude.exe'),
        ],
      );

      final snap = await action.syncNow(retry: true, fetchFlows: true);
      expect(snap.component, 'running');
      expect(bridge.lastRetry, isTrue);

      final rule = container.read(processRoutingSettingProvider).rules.single;
      expect(rule.learnedPaths, [
        r'C:\Program Files\WindowsApps\Claude_2.0_x64__pzs8sxrjxfjjc\claude.exe',
        r'D:\Extra\claude.exe',
      ]);
    },
  );

  test(
    'AI app rules support independent proxy selection and conflict cleanup',
    () {
      final action = container.read(procRouteActionProvider.notifier);
      const app = AiAppCatalogEntry(
        id: 'chatgpt',
        name: 'ChatGPT',
        icon: '',
        downloadUrl: 'https://chatgpt.com/download',
        testUrl: 'https://chatgpt.com',
        processes: ['ChatGPT.exe', 'Codex.exe'],
      );

      action.setAiAppProxy(app, 'JP 01');
      final rule = action.ruleForAiApp('chatgpt');
      expect(rule, isNotNull);
      expect(rule!.enabled, isFalse);
      expect(rule.targetKind, ProcessTargetKind.proxy);
      expect(rule.targetValue, 'JP 01');
      expect(rule.onFault, ProcessFaultPolicy.block);

      action.setAiAppEnabled(app, true);
      expect(action.ruleForAiApp('chatgpt')!.enabled, isTrue);
    },
  );
}
