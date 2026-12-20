import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

class _FakeProcRouteBridge implements ProcRouteBridge {
  Map<String, dynamic>? lastDesired;
  bool lastRetry = false;
  bool goodbyeCalled = false;
  final List<String> serviceCommands = [];
  List<StorePackageEvent> pendingStoreEvents = [];
  ProcSyncSnapshot nextSnapshot = const ProcSyncSnapshot(
    component: 'running',
    confirmed: true,
  );
  List<AiAppDetectResult> detectResults = const [];
  List<InstalledApp> installedApps = const [];
  InstalledApp? resolvedCustomApp;
  Map<String, String> extractedIcons = const {};
  String? launchedTarget;

  @override
  Future<List<InstalledApp>> scanInstalledApps() async => installedApps;

  @override
  Future<InstalledApp?> resolveAppExecutables(String exePath) async =>
      resolvedCustomApp;

  @override
  Future<Map<String, String>> extractAppIcons(
    List<AppIconRequest> targets,
  ) async => {
    for (final t in targets)
      if (extractedIcons.containsKey(t.key)) t.key: extractedIcons[t.key]!,
  };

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
  Future<void> serviceCommand(String action) async {
    serviceCommands.add(action);
  }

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

  test(
    'Windows ARM64 disables process routing pipe calls and allows residual uninstall',
    () async {
      loadAppLocalizations(const Locale('zh'));
      // Native x64 Windows test host exercises real IsWow64Process2 FFI.
      expect(system.isWindowsArm64, isFalse);
      expect(system.supportsProcessRouting, isTrue);

      system.debugWindowsArm64Override = true;
      addTearDown(() => system.debugWindowsArm64Override = null);

      expect(system.isWindowsArm64, isTrue);
      expect(system.supportsProcessRouting, isFalse);

      final armContainer = ProviderContainer(
        overrides: [procRouteBridgeProvider.overrideWithValue(bridge)],
      );
      addTearDown(armContainer.dispose);

      expect(
        armContainer.read(procRouteSnapshotProvider).component,
        'unsupportedArm64',
      );

      final action = armContainer.read(procRouteActionProvider.notifier);
      action.setMasterEnabled(true);
      expect(armContainer.read(processRoutingSettingProvider).enabled, isFalse);

      // Even if a persisted config had enabled=true, hidden ports are suppressed.
      armContainer
          .read(processRoutingSettingProvider.notifier)
          .value = const ProcessRoutingConfig(
        enabled: true,
        rules: [
          ProcessRule(
            id: 'r1',
            name: 'App',
            processes: [
              ProcessEntry(pattern: 'app.exe', kind: ProcessMatchKind.name),
            ],
            targetKind: ProcessTargetKind.proxy,
            targetValue: 'US 01',
          ),
        ],
      );
      expect(
        armContainer.read(listenerYamlPlanProvider).hiddenRulePorts,
        isEmpty,
      );

      final snap = await action.syncNow(retry: true, fetchFlows: true);
      expect(snap.component, 'unsupportedArm64');
      expect(bridge.lastDesired, isNull);

      await action.goodbyeOnExit();
      expect(bridge.goodbyeCalled, isFalse);

      await expectLater(
        action.installService(),
        throwsA(isA<MessageException>()),
      );
      expect(bridge.serviceCommands, isEmpty);

      const app = AiAppCatalogEntry(
        id: 'chatgpt',
        name: 'ChatGPT',
        icon: '',
        downloadUrl: 'https://chatgpt.com/download',
        testUrl: 'https://chatgpt.com',
        processes: ['ChatGPT.exe'],
      );
      await expectLater(
        action.launchAiApp(app),
        throwsA(isA<MessageException>()),
      );
      expect(bridge.launchedTarget, isNull);

      await action.uninstallService();
      expect(bridge.serviceCommands, ['uninstall']);
      expect(bridge.lastDesired, isNull);
      expect(
        armContainer.read(procRouteSnapshotProvider).component,
        'unsupportedArm64',
      );
    },
  );

  test(
    'ARM64 applies process rules with the proxy alone and preserves TUN',
    () async {
      loadAppLocalizations(const Locale('zh'));
      system.debugWindowsArm64Override = true;
      system.debugNativeWindowsArm64Override = true;
      addTearDown(() {
        system.debugWindowsArm64Override = null;
        system.debugNativeWindowsArm64Override = null;
      });

      expect(system.usesWinDivertProcessRouting, isFalse);
      expect(system.usesCoreProcessRouting, isTrue);
      expect(system.supportsProcessRouting, isTrue);

      final armContainer = ProviderContainer(
        overrides: [procRouteBridgeProvider.overrideWithValue(bridge)],
      );
      addTearDown(armContainer.dispose);

      final action = armContainer.read(procRouteActionProvider.notifier);
      expect(armContainer.read(procRouteSnapshotProvider).component, 'stopped');

      final snapOff = await action.syncNow(fetchFlows: true);
      expect(snapOff.component, 'stopped');
      expect(bridge.lastDesired, isNull);

      armContainer.read(runTimeProvider.notifier).value = 1000;
      action.setMasterEnabled(true);
      await action.syncNow();
      expect(armContainer.read(patchClashConfigProvider).tun.enable, isFalse);
      armContainer
          .read(networkSettingProvider.notifier)
          .update((s) => s.copyWith(systemProxy: false));
      expect((await action.syncNow()).component, 'noApps');
      expect(armContainer.read(patchClashConfigProvider).tun.enable, isFalse);
      armContainer
          .read(networkSettingProvider.notifier)
          .update((s) => s.copyWith(systemProxy: true));
      await action.syncNow();
      expect(armContainer.read(networkSettingProvider).systemProxy, isTrue);
      expect(armContainer.read(patchClashConfigProvider).tun.enable, isFalse);
      expect(armContainer.read(processRoutingSettingProvider).enabled, isTrue);
      expect(armContainer.read(procRouteSnapshotProvider).component, 'running');
      expect(armContainer.read(procRouteSnapshotProvider).confirmed, isTrue);
      expect(bridge.lastDesired, isNull);

      armContainer
          .read(patchClashConfigProvider.notifier)
          .update((s) => s.copyWith.tun(enable: true));
      action.setMasterEnabled(false);
      action.setMasterEnabled(true);
      expect(armContainer.read(patchClashConfigProvider).tun.enable, isTrue);
      await action.goodbyeOnExit();
      expect(bridge.goodbyeCalled, isFalse);
    },
  );

  test(
    'addInstalledApp groups companion exes, deduplicates, and updates target & fault policy',
    () async {
      final action = container.read(procRouteActionProvider.notifier);
      const app = InstalledApp(
        id: 'exe:c:\\apps\\antigravity\\antigravity.exe',
        name: 'Antigravity',
        source: 'startMenu',
        targetKind: 'exe',
        targetValue: r'C:\Apps\Antigravity\Antigravity.exe',
        installDir: r'C:\Apps\Antigravity',
        processes: [
          'Antigravity.exe',
          'language_server.exe',
          'antigravity.exe',
        ],
        running: true,
        localIcon: 'iVBORw0KGgo=',
      );

      final added = action.addInstalledApp(app);
      expect(added.name, 'Antigravity');
      expect(added.processes.map((p) => p.pattern).toList(), [
        'Antigravity.exe',
        'language_server.exe',
      ]);
      expect(added.appTargetKind, 'exe');
      expect(added.appTargetValue, r'C:\Apps\Antigravity\Antigravity.exe');
      expect(added.appInstallDir, r'C:\Apps\Antigravity');
      expect(
        container.read(appIconsProvider)[app.iconCacheKey],
        'iVBORw0KGgo=',
      );
      expect(container.read(processRoutingSettingProvider).rules, hasLength(1));

      // Re-adding the same installed app updates existing rule instead of duplicating.
      final updated = action.addInstalledApp(
        const InstalledApp(
          id: 'exe:c:\\apps\\antigravity\\antigravity.exe',
          name: 'Antigravity',
          source: 'startMenu',
          targetKind: 'exe',
          targetValue: r'C:\Apps\Antigravity\Antigravity.exe',
          installDir: r'C:\Apps\Antigravity',
          processes: ['Antigravity.exe', 'language_server.exe', 'helper.exe'],
          running: true,
        ),
      );
      expect(updated.id, added.id);
      expect(container.read(processRoutingSettingProvider).rules, hasLength(1));
      expect(
        container
            .read(processRoutingSettingProvider)
            .rules
            .single
            .processes
            .length,
        3,
      );

      // Inline target switching & fault policy toggle.
      action.updateRuleTarget(
        added.id,
        targetKind: ProcessTargetKind.proxy,
        targetValue: 'TW 01',
      );
      var rule = container.read(processRoutingSettingProvider).rules.single;
      expect(rule.targetKind, ProcessTargetKind.proxy);
      expect(rule.targetValue, 'TW 01');

      action.updateRuleTarget(added.id, targetKind: ProcessTargetKind.block);
      rule = container.read(processRoutingSettingProvider).rules.single;
      expect(rule.targetKind, ProcessTargetKind.block);
      expect(rule.targetValue, isNull);

      expect(rule.onFault, ProcessFaultPolicy.block);
      action.toggleRuleFaultPolicy(added.id);
      rule = container.read(processRoutingSettingProvider).rules.single;
      expect(rule.onFault, ProcessFaultPolicy.direct);
      action.toggleRuleFaultPolicy(added.id);
      rule = container.read(processRoutingSettingProvider).rules.single;
      expect(rule.onFault, ProcessFaultPolicy.block);
    },
  );

  test(
    'computeAppTrafficStats combines WinDivert flows and Mihomo TUN trackers',
    () {
      const rule = ProcessRule(
        id: 'app_chatgpt',
        name: 'ChatGPT',
        processes: [
          ProcessEntry(pattern: 'ChatGPT.exe', kind: ProcessMatchKind.name),
          ProcessEntry(pattern: 'Codex.exe', kind: ProcessMatchKind.name),
        ],
      );

      // Case 1: x64 WinDivert flows with ruleId + rate
      const snapshot = ProcSyncSnapshot(
        component: 'running',
        confirmed: true,
        flows: [
          ProcFlow(
            pid: 100,
            ruleId: 'app_chatgpt',
            exePath: r'C:\Apps\ChatGPT.exe',
            host: 'api.openai.com',
            port: 443,
            sent: 2048,
            received: 8192,
          ),
          ProcFlow(
            pid: 101,
            ruleId: 'other_rule',
            exePath: r'C:\Apps\Other.exe',
            host: 'example.com',
            port: 443,
            sent: 99999,
            received: 99999,
          ),
        ],
        ruleRates: {'app_chatgpt': ProcRuleRate(upBps: 512, downBps: 4096)},
      );
      final statsWinDivert = computeAppTrafficStats(
        rule,
        snapshot: snapshot,
        trackers: const [],
      );
      expect(statsWinDivert.uploadBytes, 2048);
      expect(statsWinDivert.downloadBytes, 8192);
      expect(statsWinDivert.connections, 1);
      expect(statsWinDivert.upBps, 512);
      expect(statsWinDivert.downBps, 4096);

      // Case 2: ARM64 TUN trackers (no WinDivert flows) matching companion exe
      final tunTrackers = [
        TrackerInfo(
          id: 't1',
          upload: 1024,
          download: 4096,
          start: DateTime.now(),
          metadata: const Metadata(
            process: 'Codex.exe',
            processPath: r'C:\Apps\Codex.exe',
          ),
          chains: const ['TW 01'],
          rule: 'PROCESS-NAME,Codex.exe',
          rulePayload: 'Codex.exe',
          uploadSpeed: 128,
          downloadSpeed: 1024,
        ),
        TrackerInfo(
          id: 't2',
          upload: 500,
          download: 1500,
          start: DateTime.now(),
          metadata: const Metadata(
            process: 'ChatGPT.exe',
            processPath: r'C:\Apps\ChatGPT.exe',
          ),
          chains: const ['TW 01'],
          rule: 'PROCESS-NAME,ChatGPT.exe',
          rulePayload: 'ChatGPT.exe',
        ),
      ];
      final statsTun = computeAppTrafficStats(
        rule,
        snapshot: const ProcSyncSnapshot(component: 'running', confirmed: true),
        trackers: tunTrackers,
      );
      expect(statsTun.uploadBytes, 1524);
      expect(statsTun.downloadBytes, 5596);
      expect(statsTun.connections, 2);
      expect(statsTun.upBps, 128);
      expect(statsTun.downBps, 1024);
    },
  );
}
