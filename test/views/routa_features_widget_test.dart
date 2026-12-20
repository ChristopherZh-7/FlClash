import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/core.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/manager/manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/views/config/general.dart';
import 'package:fl_clash/views/dashboard/layout.dart';
import 'package:fl_clash/views/dashboard/widgets/live_status.dart';
import 'package:fl_clash/views/dashboard/widgets/profiles.dart';
import 'package:fl_clash/views/listeners/proxy_picker_sheet.dart';
import 'package:fl_clash/views/process_routing/process_entry_badge.dart';
import 'package:fl_clash/views/process_routing/process_rule_form_sheet.dart';
import 'package:fl_clash/views/process_routing/service_status_banner.dart';
import 'package:fl_clash/views/views.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';

class _MockCoreHandler extends Mock implements CoreHandlerInterface {}

class _FakeBridge implements ProcRouteBridge {
  int syncCalls = 0;
  ProcSyncSnapshot? nextSnapshot;
  Completer<List<RunningProcess>>? listProcessesGate;
  List<InstalledApp> installedApps = const [
    InstalledApp(
      id: 'exe:c:\\apps\\antigravity\\antigravity.exe',
      name: 'Antigravity',
      source: 'startMenu',
      targetKind: 'exe',
      targetValue: r'C:\Apps\Antigravity\Antigravity.exe',
      installDir: r'C:\Apps\Antigravity',
      processes: ['Antigravity.exe', 'language_server.exe'],
      running: true,
    ),
    InstalledApp(
      id: 'aumid:openai.chatgpt_2p2nqsd0c76g0!app',
      name: 'ChatGPT',
      source: 'store',
      targetKind: 'aumid',
      targetValue: 'OpenAI.ChatGPT_2p2nqsd0c76g0!App',
      installDir: r'C:\Program Files\WindowsApps\OpenAI.ChatGPT',
      processes: ['ChatGPT.exe', 'Codex.exe'],
      running: false,
    ),
    InstalledApp(
      id: 'exe:c:\\program files\\discord\\discord.exe',
      name: 'Discord',
      source: 'startMenu',
      targetKind: 'exe',
      targetValue: r'C:\Program Files\Discord\Discord.exe',
      installDir: r'C:\Program Files\Discord',
      processes: ['Discord.exe'],
      running: true,
    ),
    InstalledApp(
      id: 'exe:c:\\apps\\telegram\\telegram.exe',
      name: 'Telegram',
      source: 'registry',
      targetKind: 'exe',
      targetValue: r'C:\Apps\Telegram\Telegram.exe',
      installDir: r'C:\Apps\Telegram',
      processes: ['Telegram.exe'],
      running: false,
    ),
  ];

  @override
  Future<List<InstalledApp>> scanInstalledApps() async => installedApps;

  @override
  Future<InstalledApp?> resolveAppExecutables(String exePath) async =>
      InstalledApp(
        id: 'exe:${exePath.toLowerCase()}',
        name: 'CustomTool',
        source: 'custom',
        targetKind: 'exe',
        targetValue: exePath,
        processes: const ['CustomTool.exe', 'CustomWorker.exe'],
      );

  @override
  Future<Map<String, String>> extractAppIcons(
    List<AppIconRequest> targets,
  ) async => const {};

  @override
  Future<void> cleanupFilters() async {}

  @override
  Future<List<AiAppDetectResult>> detectAiApps(
    List<AiAppCatalogEntry> catalog,
  ) async => [
    for (final app in catalog)
      AiAppDetectResult(
        id: app.id,
        installed:
            app.id == 'chatgpt' ||
            app.id == 'antigravity' ||
            app.id == 'opencode',
        running: app.id == 'antigravity',
        targetKind: app.id == 'antigravity' ? 'exe' : null,
        targetValue: app.id == 'antigravity'
            ? r'C:\Apps\Antigravity.exe'
            : null,
      ),
  ];

  @override
  Future<bool> goodbye() async => true;

  @override
  Future<String> launchAiApp({
    required List<String> processes,
    required String targetKind,
    required String targetValue,
  }) async => 'launched';

  @override
  Future<List<RunningProcess>> listProcesses() async {
    final gate = listProcessesGate;
    if (gate != null) {
      return gate.future;
    }
    return const [
      RunningProcess(
        pid: 1001,
        name: 'Antigravity.exe',
        exePath: r'C:\Apps\Antigravity.exe',
      ),
      RunningProcess(
        pid: 1002,
        name: 'Cursor.exe',
        exePath: r'C:\Apps\Cursor.exe',
      ),
      RunningProcess(pid: 1003, name: 'ElevatedTool.exe', exePath: ''),
    ];
  }

  @override
  Future<List<StorePackageEvent>> pollStoreEvents() async => const [];

  @override
  Future<void> serviceCommand(String action) async {}

  @override
  Future<ProcSyncSnapshot> sync({
    required Map<String, dynamic> desired,
    required bool retry,
    required bool fetchFlows,
  }) async {
    syncCalls++;
    return nextSnapshot ??
        const ProcSyncSnapshot(
          component: 'running',
          confirmed: true,
          flows: [
            ProcFlow(
              pid: 1001,
              ruleId: 'rule_1',
              exePath: r'C:\Apps\Antigravity.exe',
              host: '142.250.1.1',
              port: 443,
              sent: 4096,
              received: 16384,
            ),
          ],
        );
  }
}

Widget _buildApp({
  required ProviderContainer container,
  required GlobalKey<NavigatorState> navKey,
  required Widget home,
}) {
  return UncontrolledProviderScope(
    container: container,
    child: Consumer(
      builder: (_, ref, _) => PrismApp(
        debugShowCheckedModeBanner: false,
        navigatorKey: navKey,
        localizationsDelegates: const [
          appLocalizationsDelegate,
          AppUiLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        builder: (_, child) => ThemeManager(child: child!),
        locale: const Locale('zh'),
        supportedLocales: AppLocalizations.supportedLocales,
        themeMode: ThemeMode.light,
        theme: watchAppTheme(ref, Brightness.light),
        darkTheme: watchAppTheme(ref, Brightness.dark),
        home: home,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    loadAppLocalizations(const Locale('zh'));
    globalState.packageInfo = PackageInfo(
      appName: appName,
      packageName: 'com.follow.clash',
      version: '0.2',
      buildNumber: '1',
    );
  });

  ProviderContainer makeContainer(
    _FakeBridge bridge, {
    List<ListenerStat> listenerStats = const [],
  }) {
    final mockCore = _MockCoreHandler();
    when(
      () => mockCore.getListenerStats(),
    ).thenAnswer((_) async => listenerStats);
    final container = ProviderContainer(
      overrides: [
        procRouteBridgeProvider.overrideWithValue(bridge),
        coreHandlerProvider.overrideWithValue(CoreController.test(mockCore)),
      ],
    );
    globalState.container = container;
    container.listen(configProvider, (_, _) {});
    container.listen(groupsProvider, (_, _) {});
    container
        .read(appSettingProvider.notifier)
        .update((s) => s.copyWith(locale: 'zh'));
    container.read(runTimeProvider.notifier).value = 1000;
    container
        .read(profilesProvider.notifier)
        .put(Profile.normal(label: '雷霆').copyWith(id: 1));
    container
        .read(profilesProvider.notifier)
        .put(Profile.normal(label: '星辰').copyWith(id: 2));
    container.read(currentProfileIdProvider.notifier).value = 1;
    container.read(groupsProvider.notifier).value = const [
      Group(
        name: 'Proxy',
        type: GroupType.Selector,
        now: 'SG 01',
        hidden: false,
        all: [
          Proxy(name: 'SG 01', type: 'Trojan'),
          Proxy(name: 'JP 01', type: 'VLESS'),
        ],
      ),
      Group(
        name: '[星辰] 自动选择',
        type: GroupType.URLTest,
        now: '[星辰] HK 01',
        hidden: false,
        all: [Proxy(name: '[星辰] HK 01', type: 'VMess')],
      ),
    ];
    return container;
  }

  testWidgets('ListenersView renders multi-listeners and form/picker sheets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final bridge = _FakeBridge();
    final container = makeContainer(bridge);
    addTearDown(container.dispose);

    container.read(customListenersProvider.notifier).value = const [
      CustomListener(
        id: 'l2',
        name: '节点二',
        type: ProxyListenerType.socks,
        port: 7882,
        enabled: true,
        targetMode: ListenerTargetMode.proxyWithBypass,
        targetProxy: 'JP 01',
      ),
    ];

    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      _buildApp(
        container: container,
        navKey: navKey,
        home: const ListenersView(),
      ),
    );
    await tester.pumpAndSettle();

    // Built-in Default Listener (7890) is always present alongside extra listeners.
    expect(find.text('默认监听器'), findsOneWidget);
    expect(find.text('127.0.0.1:7890 · Mixed'), findsOneWidget);
    expect(find.text('节点二'), findsOneWidget);
    expect(find.text('JP 01'), findsOneWidget);
    expect(
      find.text(currentAppLocalizations.listenerFollowRules),
      findsWidgets,
    );

    // Header controls & metric columns must align pixel-for-pixel across cards
    // (Default Mixed card without delete vs custom SOCKS card with delete).
    final switches = find.byType(Switch);
    expect(switches, findsNWidgets(2));
    expect(
      tester.getTopLeft(switches.at(0)).dx,
      tester.getTopLeft(switches.at(1)).dx,
    );
    final editButtons = find.byTooltip(currentAppLocalizations.edit);
    expect(editButtons, findsNWidgets(2));
    expect(
      tester.getTopLeft(editButtons.at(0)).dx,
      tester.getTopLeft(editButtons.at(1)).dx,
    );
    final uploadLabels = find.text(currentAppLocalizations.listenerUploadSpeed);
    expect(uploadLabels, findsNWidgets(2));
    expect(
      tester.getTopLeft(uploadLabels.at(0)).dx,
      tester.getTopLeft(uploadLabels.at(1)).dx,
    );

    await tester.tap(find.byTooltip(currentAppLocalizations.listenerAdd));
    await tester.pumpAndSettle();
    expect(find.text('7881'), findsWidgets);
    navKey.currentState?.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('JP 01'));
    await tester.pumpAndSettle();
    // Routa-style centered modal shows profile filter pills & collapsible Proxy group / Proxies sections.
    expect(find.text('全部分组'), findsOneWidget);
    expect(find.text('雷霆'), findsWidgets);
    expect(find.text('星辰'), findsWidgets);
    expect(find.text('延迟排序'), findsOneWidget);
    expect(find.text('测延迟'), findsOneWidget);
    // Both Proxy group and Proxies start collapsed when a profile is expanded.
    final picker = find.byType(ProxyPickerSheet);
    expect(
      find.descendant(of: picker, matching: find.text('SG 01')),
      findsNothing,
    );
    expect(
      find.descendant(of: picker, matching: find.text('自动选择')),
      findsNothing,
    );
    expect(
      find.descendant(of: picker, matching: find.text('HK 01')),
      findsNothing,
    );
    // Tap 星辰 filter pill -> still shows collapsible Proxy group & Proxies headers.
    await tester.tap(
      find.descendant(of: picker, matching: find.text('星辰')).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: picker, matching: find.text('自动选择')),
      findsNothing,
    );
    expect(
      find.descendant(of: picker, matching: find.text('HK 01')),
      findsNothing,
    );
    // Expand Proxy group & Proxies inside 星辰.
    await tester.tap(
      find
          .descendant(
            of: picker,
            matching: find.text(currentAppLocalizations.proxyGroup),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: picker, matching: find.text('自动选择')),
      findsOneWidget,
    );
    await tester.tap(
      find
          .descendant(
            of: picker,
            matching: find.text(currentAppLocalizations.proxies),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: picker, matching: find.text('HK 01')),
      findsOneWidget,
    );
    navKey.currentState?.pop();
    await tester.pumpAndSettle();
  });

  testWidgets(
    'Seamless WindowHeaderLayout overlays content and LiveStatusButton hides healthy check',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final bridge = _FakeBridge();
      final container = makeContainer(bridge);
      addTearDown(container.dispose);
      container.read(proxiesStyleSettingProvider.notifier).value =
          const ProxiesStyleProps(type: ProxiesType.list);
      container.read(coreStatusProvider.notifier).value = CoreStatus.connected;

      final caption = ValueNotifier(const WindowCaptionState());
      addTearDown(caption.dispose);
      double? childTopPadding;
      final navKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        _buildApp(
          container: container,
          navKey: navKey,
          home: WindowHeaderLayout(
            height: 32,
            overlay: true,
            header: WindowHeaderBar(
              height: 32,
              seamless: true,
              onDragStart: () {},
              onDoubleTap: () {},
              actions: WindowHeaderActions(
                state: caption,
                onPin: () {},
                onMinimize: () {},
                onMaximize: () {},
                onClose: () {},
              ),
            ),
            child: Builder(
              builder: (context) {
                childTopPadding = MediaQuery.paddingOf(context).top;
                return const Center(
                  key: Key('seamless-body'),
                  child: LiveStatusButton(separateCore: true),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.getRect(find.byKey(const Key('seamless-body'))).top, 0);
      expect(childTopPadding, 32);
      expect(find.byTooltip(currentAppLocalizations.liveStatus), findsNothing);
    },
  );

  testWidgets('AiAppsView displays catalog apps and detection status', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final bridge = _FakeBridge();
    final container = makeContainer(bridge);
    addTearDown(container.dispose);

    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      _buildApp(container: container, navKey: navKey, home: const AiAppsView()),
    );
    await tester.runAsync(() async {
      await container.read(aiAppsCatalogProvider.future);
      await container
          .read(procRouteActionProvider.notifier)
          .refreshAiAppsDetection();
    });
    await tester.pumpAndSettle();

    expect(find.text('ChatGPT'), findsOneWidget);
    expect(find.text('Claude'), findsOneWidget);
    expect(find.text('Cursor'), findsOneWidget);
    expect(find.text('Antigravity'), findsOneWidget);
    expect(find.text('OpenCode'), findsOneWidget);
    expect(find.text('OpenCode.exe, opencode-cli.exe'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.byType(Switch)),
      findsNothing,
    );
  });

  testWidgets('ProcessRoutingView renders rules, add sheet, and flows sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final bridge = _FakeBridge();
    final container = makeContainer(bridge);
    addTearDown(container.dispose);

    container
        .read(processRoutingSettingProvider.notifier)
        .value = const ProcessRoutingConfig(
      enabled: true,
      rules: [
        ProcessRule(
          id: 'rule_1',
          name: 'Antigravity',
          enabled: true,
          processes: [
            ProcessEntry(
              pattern: 'Antigravity.exe',
              kind: ProcessMatchKind.name,
            ),
          ],
          targetKind: ProcessTargetKind.proxy,
          targetValue: 'SG 01',
          onFault: ProcessFaultPolicy.block,
        ),
      ],
    );

    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      _buildApp(
        container: container,
        navKey: navKey,
        home: const ProcessRoutingView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Antigravity'), findsOneWidget);
    expect(find.text('Antigravity.exe'), findsOneWidget);

    if (system.isWindows) {
      await tester.tap(find.byTooltip(currentAppLocalizations.procAddRule));
      await tester.pumpAndSettle();
      expect(find.text(currentAppLocalizations.procRuleName), findsWidgets);
      navKey.currentState?.pop();
      await tester.pumpAndSettle();

      // Healthy service banner stays hidden; Flows & maintenance live in the More menu.
      expect(
        find.text(currentAppLocalizations.procServiceRunning),
        findsNothing,
      );
      await tester.tap(find.byTooltip(currentAppLocalizations.more));
      await tester.pumpAndSettle();
      await tester.tap(find.text(currentAppLocalizations.procFlows));
      await tester.pumpAndSettle();
      expect(find.text(currentAppLocalizations.procFlows), findsOneWidget);
      navKey.currentState?.pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('ListenersView distinguishes port-busy failure from stopped', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final bridge = _FakeBridge();
    final stats = [
      const ListenerStat(
        name: defaultListenerId,
        running: true,
        address: '127.0.0.1:7890',
      ),
      ListenerStat(name: customListenerInboundName('l_busy'), running: false),
    ];
    final container = makeContainer(bridge, listenerStats: stats);
    addTearDown(container.dispose);

    container.read(customListenersProvider.notifier).value = const [
      CustomListener(
        id: 'l_busy',
        name: '奶昔',
        type: ProxyListenerType.mixed,
        port: 7881,
        enabled: true,
        targetMode: ListenerTargetMode.proxyWithBypass,
        targetProxy: 'SG 01',
      ),
    ];
    container.read(listenerStatsProvider.notifier).value = {
      for (final s in stats) s.name: s,
    };

    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      _buildApp(
        container: container,
        navKey: navKey,
        home: const ListenersView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(currentAppLocalizations.listenerRunning), findsOneWidget);
    expect(find.text('端口占用'), findsOneWidget);
  });

  testWidgets(
    'ProcServiceBanner suppresses stale interruptions and clears on retry',
    (tester) async {
      final bridge = _FakeBridge();
      final container = makeContainer(bridge);
      addTearDown(container.dispose);
      container.read(proxiesStyleSettingProvider.notifier).value =
          const ProxiesStyleProps(type: ProxiesType.list);

      // 1. Stale interruption from before this session while disabled -> hidden.
      container
          .read(procRouteSnapshotProvider.notifier)
          .value = ProcSyncSnapshot(
        component: 'running',
        confirmed: true,
        status: ProcSvcStatus(
          version: 5,
          ownerSid: 'S-1-5-21-test',
          lastInterruption: ProcInterruption(
            atUnix: procRouteSessionStartUnix - 60,
            reason: 'FlClash 意外退出',
          ),
        ),
      );

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        _buildApp(
          container: container,
          navKey: navKey,
          home: const Scaffold(title: 'Test', body: ProcServiceBanner()),
        ),
      );
      await tester.pumpAndSettle();

      if (system.isWindows) {
        expect(find.text('FlClash 意外退出'), findsNothing);

        // 2. Fresh in-session interruption -> visible until Retry acknowledges it.
        final freshSnap = ProcSyncSnapshot(
          component: 'running',
          confirmed: true,
          status: ProcSvcStatus(
            version: 5,
            ownerSid: 'S-1-5-21-test',
            lastInterruption: ProcInterruption(
              atUnix: procRouteSessionStartUnix + 30,
              reason: '分流服务意外退出后已重启',
            ),
          ),
        );
        bridge.nextSnapshot = freshSnap;
        container.read(procRouteSnapshotProvider.notifier).value = freshSnap;
        await tester.pumpAndSettle();
        expect(find.text('分流服务意外退出后已重启'), findsOneWidget);

        await tester.tap(find.text(currentAppLocalizations.procRetrySync));
        await tester.pumpAndSettle();
        expect(find.text('分流服务意外退出后已重启'), findsNothing);
      }
    },
  );

  testWidgets('ProfilesView more menu opens cleanly below the button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final bridge = _FakeBridge();
    final container = makeContainer(bridge);
    addTearDown(container.dispose);

    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      _buildApp(
        container: container,
        navKey: navKey,
        home: const ProfilesView(),
      ),
    );
    await tester.pumpAndSettle();

    final moreButton = find.byTooltip(currentAppLocalizations.more).first;
    final buttonRect = tester.getRect(moreButton);
    await tester.tap(moreButton);
    await tester.pumpAndSettle();

    final editItem = find.text(currentAppLocalizations.edit);
    expect(editItem, findsOneWidget);
    final editRect = tester.getRect(editItem);
    expect(editRect.top, greaterThanOrEqualTo(buttonRect.bottom));
  });

  testWidgets(
    'ProfilesView blocks deleting a profile used by an enabled listener',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final bridge = _FakeBridge();
      final container = makeContainer(bridge);
      addTearDown(container.dispose);
      container.read(proxiesStyleSettingProvider.notifier).value =
          const ProxiesStyleProps(type: ProxiesType.list);

      container.read(customListenersProvider.notifier).value = const [
        CustomListener(
          id: 'l_star',
          name: '星辰端口',
          type: ProxyListenerType.mixed,
          port: 7882,
          enabled: true,
          targetMode: ListenerTargetMode.proxy,
          targetProxy: '[星辰] HK 01',
        ),
      ];

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        _buildApp(
          container: container,
          navKey: navKey,
          home: const ProfilesView(),
        ),
      );
      await tester.pumpAndSettle();

      // Open More menu on the 2nd profile (星辰) and click Delete.
      await tester.tap(find.byTooltip(currentAppLocalizations.more).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text(currentAppLocalizations.delete));
      await tester.pumpAndSettle();

      // Deletion must be blocked with an alert mentioning the active listener.
      expect(find.textContaining('星辰端口', findRichText: true), findsOneWidget);
      expect(container.read(profilesProvider).length, 2);
    },
  );

  testWidgets('Edit Listener opens as a centered modal instead of SideSheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final bridge = _FakeBridge();
    final container = makeContainer(bridge);
    addTearDown(container.dispose);

    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      _buildApp(
        container: container,
        navKey: navKey,
        home: const ListenersView(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(currentAppLocalizations.listenerAdd));
    await tester.pumpAndSettle();

    expect(find.byType(SideSheet), findsNothing);
    expect(find.text('7881'), findsWidgets);
    navKey.currentState?.pop();
    await tester.pumpAndSettle();
  });

  testWidgets(
    'ProxiesView in desktop centered modal keeps header clear and search in bar',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final bridge = _FakeBridge();
      final container = makeContainer(bridge);
      addTearDown(container.dispose);
      container.read(proxiesStyleSettingProvider.notifier).value =
          const ProxiesStyleProps(type: ProxiesType.list);

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        _buildApp(
          container: container,
          navKey: navKey,
          home: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => showNestedSheet<void>(
                  context,
                  builder: (_) => const ProxiesView(picker: true),
                ),
                child: const Text('open proxies'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('open proxies'));
      await tester.pumpAndSettle();

      // Search must NOT float at the bottom covering list cards.
      expect(find.byType(SearchField), findsNothing);
      final appBar = find.descendant(
        of: find.byType(ProxiesView),
        matching: find.byType(AppBar),
      );
      final searchBtn = find.descendant(
        of: appBar,
        matching: find.byTooltip(
          UiLocalizations.of(tester.element(appBar)).search,
        ),
      );
      expect(searchBtn, findsOneWidget);

      // The scrollable body and first group must start strictly below AppBar.
      final appBarRect = tester.getRect(appBar);
      final firstGroupRect = tester.getRect(
        find.text('Proxy', findRichText: true).first,
      );
      expect(firstGroupRect.top, greaterThanOrEqualTo(appBarRect.bottom));

      // Opening search places the SearchField inside the top bar, not at bottom.
      await tester.tap(searchBtn);
      await tester.pumpAndSettle();
      final field = find.byType(SearchField);
      expect(field, findsOneWidget);
      final fieldRect = tester.getRect(field);
      expect(fieldRect.top, greaterThanOrEqualTo(appBarRect.top - 2));
      expect(fieldRect.bottom, lessThanOrEqualTo(appBarRect.bottom + 2));

      navKey.currentState?.pop();
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'ProcessRuleFormSheet By Name / By Path modes stay synced with picker, browse button, and clear badges',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final bridge = _FakeBridge();
      final container = makeContainer(bridge);
      addTearDown(container.dispose);

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        _buildApp(
          container: container,
          navKey: navKey,
          home: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => showNestedSheet<bool>(
                  context,
                  builder: (_) => const ProcessRuleFormSheet(),
                ),
                child: const Text('open rule form'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('open rule form'));
      await tester.pumpAndSettle();

      // Default mode is By Name: Browse button hidden, Name hint shown.
      expect(find.text(currentAppLocalizations.procBrowseExe), findsNothing);
      expect(
        find.text(currentAppLocalizations.procManualHintName),
        findsOneWidget,
      );

      // Bare name without .exe auto-appends .exe and renders a ProcessEntryTile with badge.
      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(1), 'WhatsApp');
      await tester.tap(find.text(currentAppLocalizations.add));
      await tester.pumpAndSettle();

      expect(find.byType(ProcessEntryTile), findsOneWidget);
      expect(find.byType(ProcessMatchBadge), findsOneWidget);
      expect(find.text('WhatsApp.exe'), findsOneWidget);

      // Switch to By Path: Browse button appears, Path hint shown.
      await tester.tap(find.text(currentAppLocalizations.procMatchByPath));
      await tester.pumpAndSettle();
      expect(find.text(currentAppLocalizations.procBrowseExe), findsOneWidget);
      expect(
        find.text(currentAppLocalizations.procManualHintPath),
        findsOneWidget,
      );

      // Open Running Process picker while By Path is selected -> opens in an
      // independent fixed-height dialog with always-visible SearchField, shows
      // an error for pathless elevated processes in By Path mode, and preserves
      // By Path mode when picking a valid process!
      await tester.tap(find.text(currentAppLocalizations.procPickRunning));
      await tester.pumpAndSettle();
      expect(find.byType(SearchField), findsOneWidget);

      // Tapping a pathless elevated process in By Path mode displays an inline error.
      await tester.tap(find.text('ElevatedTool.exe'));
      await tester.pumpAndSettle();
      expect(
        find.text(currentAppLocalizations.procErrNoExePath),
        findsOneWidget,
      );

      // Filter by search query and pick Antigravity.exe.
      await tester.enterText(find.byType(SearchField), 'anti');
      await tester.pumpAndSettle();
      expect(find.text('Cursor.exe'), findsNothing);
      await tester.tap(find.text('Antigravity.exe').last);
      await tester.pumpAndSettle();

      expect(find.byType(ProcessEntryTile), findsNWidgets(2));
      expect(find.text(r'C:\Apps\Antigravity.exe'), findsOneWidget);

      // Pending quoted path in input box auto-commits on Save.
      await tester.enterText(textFields.at(1), r'"D:\Tools\Custom.exe"');
      await tester.tap(find.text(currentAppLocalizations.save));
      await tester.pumpAndSettle();

      final savedRules = container.read(processRoutingSettingProvider).rules;
      expect(savedRules, hasLength(1));
      expect(savedRules.single.processes, hasLength(3));
      expect(
        savedRules.single.processes[0],
        const ProcessEntry(
          pattern: 'WhatsApp.exe',
          kind: ProcessMatchKind.name,
        ),
      );
      expect(
        savedRules.single.processes[1],
        const ProcessEntry(
          pattern: r'C:\Apps\Antigravity.exe',
          kind: ProcessMatchKind.path,
        ),
      );
      expect(
        savedRules.single.processes[2],
        const ProcessEntry(
          pattern: r'D:\Tools\Custom.exe',
          kind: ProcessMatchKind.path,
        ),
      );
    },
  );

  testWidgets(
    'Upstream updater prompts, auto-update toggle, and disclaimer entries are removed',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final bridge = _FakeBridge();
      final container = makeContainer(bridge);
      addTearDown(container.dispose);

      expect(
        await container.read(commonActionProvider.notifier).autoCheckUpdate(),
        isFalse,
      );

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        _buildApp(
          container: container,
          navKey: navKey,
          home: const ToolsView(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(currentAppLocalizations.disclaimer), findsNothing);

      await tester.pumpWidget(
        _buildApp(
          container: container,
          navKey: navKey,
          home: const GeneralView(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(currentAppLocalizations.autoCheckUpdate), findsNothing);

      await tester.pumpWidget(
        _buildApp(
          container: container,
          navKey: navKey,
          home: const AboutView(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(currentAppLocalizations.checkUpdate), findsNothing);
      expect(find.text('Telegram'), findsNothing);
      expect(find.text('github.com/ChristopherZh-7/FlClash'), findsOneWidget);
    },
  );

  testWidgets(
    'Windows ARM64 disables process routing polling, turns off stale enabled state, and shows uninstall banner',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      system.debugWindowsArm64Override = true;
      addTearDown(() => system.debugWindowsArm64Override = null);

      final bridge = _FakeBridge();
      final container = makeContainer(bridge);
      addTearDown(container.dispose);

      container.read(processRoutingSettingProvider.notifier).value =
          const ProcessRoutingConfig(enabled: true);

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        _buildApp(
          container: container,
          navKey: navKey,
          home: const ProcRouteManager(child: ProcessRoutingView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(container.read(processRoutingSettingProvider).enabled, isFalse);
      expect(bridge.syncCalls, 0);
      expect(
        find.text(currentAppLocalizations.procArm64Unsupported),
        findsOneWidget,
      );
      expect(
        find.text(currentAppLocalizations.procArm64UnsupportedDesc),
        findsOneWidget,
      );
      expect(
        find.text(currentAppLocalizations.procUninstallService),
        findsOneWidget,
      );
      expect(find.text(currentAppLocalizations.procMasterSwitch), findsNothing);
      expect(find.text(currentAppLocalizations.procAddRule), findsNothing);

      final aiContainer = ProviderContainer(
        overrides: [
          procRouteBridgeProvider.overrideWithValue(bridge),
          aiAppsCatalogProvider.overrideWith(
            (ref) async => const [
              AiAppCatalogEntry(
                id: 'chatgpt',
                name: 'ChatGPT',
                icon: '',
                downloadUrl: 'https://chatgpt.com',
                testUrl: 'https://chatgpt.com',
                processes: ['ChatGPT.exe'],
              ),
            ],
          ),
        ],
      );
      addTearDown(aiContainer.dispose);
      aiContainer
          .read(appSettingProvider.notifier)
          .update((s) => s.copyWith(locale: 'zh'));
      await tester.pumpWidget(
        _buildApp(
          container: aiContainer,
          navKey: GlobalKey<NavigatorState>(),
          home: const ProcRouteManager(child: AiAppsView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(bridge.syncCalls, 0);
      expect(
        find.text(currentAppLocalizations.procArm64Unsupported),
        findsOneWidget,
      );
      final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
      expect(switches, isNotEmpty);
      for (final widget in switches) {
        expect(widget.onChanged, isNull);
      }
    },
  );

  testWidgets(
    'Native Windows ARM64 shows proxy routing scope without requiring TUN',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      system.debugWindowsArm64Override = true;
      system.debugNativeWindowsArm64Override = true;
      addTearDown(() {
        system.debugWindowsArm64Override = null;
        system.debugNativeWindowsArm64Override = null;
      });

      final bridge = _FakeBridge();
      final container = makeContainer(bridge);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _buildApp(
          container: container,
          navKey: GlobalKey<NavigatorState>(),
          home: const ProcRouteManager(child: ProcessRoutingView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(bridge.syncCalls, 0);
      expect(
        find.text(currentAppLocalizations.procMasterSwitch),
        findsOneWidget,
      );
      expect(find.textContaining('请先安装 Windows Packet Filter'), findsNothing);
      container.read(procRouteActionProvider.notifier).setMasterEnabled(true);
      await tester.pumpAndSettle();
      expect(find.text('切换到仅应用'), findsOneWidget);
      await tester.tap(find.text('切换到仅应用'));
      await tester.pumpAndSettle();
      expect(container.read(networkSettingProvider).systemProxy, isTrue);
      expect(container.read(patchClashConfigProvider).tun.enable, isFalse);
      expect(find.text('请添加应用并选择代理节点。'), findsOneWidget);
      container.read(procRouteSnapshotProvider.notifier).value =
          const ProcSyncSnapshot(component: 'appsOnly', confirmed: true);
      await tester.pumpAndSettle();
      expect(find.text('仅应用接管已启动'), findsNothing);
      expect(find.text('App routing started'), findsNothing);
      expect(find.textContaining('系统代理和 TUN 已关闭'), findsNothing);
      expect(find.text('切换到仅应用'), findsNothing);
      expect(bridge.syncCalls, 0);
    },
  );

  testWidgets(
    'Pick Running Process opens immediately while refresh is pending and stays responsive',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final gate = Completer<List<RunningProcess>>();
      final bridge = _FakeBridge()..listProcessesGate = gate;
      final container = makeContainer(bridge);
      addTearDown(container.dispose);

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        _buildApp(
          container: container,
          navKey: navKey,
          home: const ProcessRoutingView(),
        ),
      );
      await tester.pumpAndSettle();

      if (system.isWindows) {
        await tester.tap(find.byTooltip(currentAppLocalizations.procAddRule));
        await tester.pumpAndSettle();

        await tester.tap(find.text(currentAppLocalizations.procPickRunning));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // Modal opens immediately with SearchField and loading indicator even before FFI completes.
        expect(find.byType(SearchField), findsOneWidget);
        expect(find.byType(ActivityIndicator), findsWidgets);

        gate.complete(const [
          RunningProcess(
            pid: 2001,
            name: 'OpenCode.exe',
            exePath:
                r'C:\Users\Test\AppData\Local\Programs\ai.opencode.desktop\OpenCode.exe',
          ),
        ]);
        await tester.pumpAndSettle();

        expect(find.text('OpenCode.exe'), findsOneWidget);
        await tester.tap(find.text('OpenCode.exe'));
        await tester.pumpAndSettle();
        expect(find.text('OpenCode.exe'), findsOneWidget);
      }
    },
  );

  testWidgets(
    'AppsView renders ProxyRouter-style app cards, live telemetry, inline route switching, and AppPickerDialog',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 860);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final bridge = _FakeBridge();
      final container = makeContainer(bridge);
      addTearDown(container.dispose);

      // Seed one routed app with active flows + one custom listener.
      container
          .read(procRouteActionProvider.notifier)
          .saveListener(
            const CustomListener(
              id: 'listener_sg',
              name: 'SG Mixed',
              port: 7888,
              type: ProxyListenerType.mixed,
              targetMode: ListenerTargetMode.proxy,
              targetProxy: 'SG 01',
            ),
          );
      container
          .read(procRouteActionProvider.notifier)
          .saveProcessRule(
            const ProcessRule(
              id: 'rule_1',
              name: 'Antigravity',
              processes: [
                ProcessEntry(
                  pattern: 'Antigravity.exe',
                  kind: ProcessMatchKind.name,
                ),
                ProcessEntry(
                  pattern: 'language_server.exe',
                  kind: ProcessMatchKind.name,
                ),
              ],
              aiAppId: 'antigravity',
            ),
          );
      container.read(procRouteActionProvider.notifier).setMasterEnabled(true);

      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        _buildApp(container: container, navKey: navKey, home: const AppsView()),
      );
      await tester.pumpAndSettle();

      // Card header, live traffic counters (4 KB up, 16 KB down, 1 conn), and recommended AI strip.
      expect(find.text('Antigravity'), findsOneWidget);
      expect(find.text(currentAppLocalizations.appsUpload), findsOneWidget);
      expect(find.text(currentAppLocalizations.appsDownload), findsOneWidget);
      expect(find.text(currentAppLocalizations.appsConns), findsOneWidget);
      expect(find.text('1'), findsWidgets);

      // Open inline outbound selector pill on the card and switch to Custom Listener.
      await tester.tap(find.text(currentAppLocalizations.procTargetDefault));
      await tester.pumpAndSettle();
      expect(find.text('SG Mixed (:7888)'), findsOneWidget);
      await tester.tap(find.text('SG Mixed (:7888)'));
      await tester.pumpAndSettle();

      final updatedRule = container
          .read(processRoutingSettingProvider)
          .rules
          .single;
      expect(updatedRule.targetKind, ProcessTargetKind.listener);
      expect(updatedRule.targetValue, 'listener_sg');

      if (system.isWindows) {
        // Open ProxyRouter-style AppPickerDialog via the '+' primary action button.
        await tester.tap(find.byTooltip(currentAppLocalizations.appsAdd));
        await tester.pumpAndSettle();

        expect(find.text('Discord'), findsOneWidget);
        expect(find.text('Telegram'), findsOneWidget);
        expect(find.text('ChatGPT'), findsWidgets);

        // Filter to Store apps only -> ChatGPT stays, Discord hides.
        await tester.tap(find.text(currentAppLocalizations.appsFilterStore));
        await tester.pumpAndSettle();
        expect(find.text('Discord'), findsNothing);
        expect(find.text('ChatGPT'), findsWidgets);

        // Switch back to All, search for Discord, and add it.
        await tester.tap(find.text(currentAppLocalizations.appsFilterAll));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(SearchField), 'Discord');
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(ListView),
            matching: find.text('Discord'),
          ),
          findsOneWidget,
        );
        expect(find.text('Telegram'), findsNothing);

        await tester.tap(find.text(currentAppLocalizations.add));
        await tester.pumpAndSettle();

        final rules = container.read(processRoutingSettingProvider).rules;
        expect(rules.any((r) => r.name == 'Discord'), isTrue);
      }
    },
  );

  testWidgets(
    'Dashboard ProfilesCard displays all profiles with quotas and supports 1-click primary switching',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final bridge = _FakeBridge();
      final container = makeContainer(bridge);
      addTearDown(container.dispose);

      const gb = 1024 * 1024 * 1024;
      final profilesNotifier = container.read(profilesProvider.notifier);
      for (final item in [
        Profile.normal(
          label: 'Nexitally_Clash',
          url: 'https://a.example/sub',
        ).copyWith(
          id: 1,
          subscriptionInfo: SubscriptionInfo(
            upload: (100 * gb).round(),
            download: (99.8 * gb).round(),
            total: 200 * gb,
          ),
        ),
        Profile.normal(label: '雷霆', url: 'https://b.example/sub').copyWith(
          id: 2,
          subscriptionInfo: SubscriptionInfo(
            upload: (0.5 * gb).round(),
            download: (1.0 * gb).round(),
            total: 1 * gb,
          ),
        ),
        Profile.normal(
          label: 'LinkCube',
          url: 'https://c.example/sub',
        ).copyWith(
          id: 3,
          subscriptionInfo: SubscriptionInfo(
            upload: (1.1 * gb).round(),
            download: (7.0 * gb).round(),
            total: 100 * gb,
          ),
        ),
      ]) {
        profilesNotifier.put(item);
      }
      container.read(currentProfileIdProvider.notifier).value = 1;

      await tester.pumpWidget(
        _buildApp(
          container: container,
          navKey: GlobalKey<NavigatorState>(),
          home: const DashboardDensityScope(
            density: DashboardDensity.standard,
            scale: 1.0,
            child: Center(
              child: SizedBox(width: 270, height: 176, child: ProfilesCard()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Count chip + all 3 profiles visible simultaneously without overflow.
      expect(find.text('3'), findsOneWidget);
      expect(find.text('Nexitally_Clash'), findsOneWidget);
      expect(find.text('雷霆'), findsOneWidget);
      expect(find.text('LinkCube'), findsOneWidget);
      final bars = find.byType(FractionallySizedBox);
      expect(bars, findsNWidgets(3));
      for (var i = 0; i < 3; i++) {
        final size = tester.getSize(bars.at(i));
        expect(size.width, greaterThan(0));
        expect(size.height, greaterThan(0));
      }
      expect(tester.takeException(), isNull);

      // Clicking LinkCube switches it to Primary Profile in one tap.
      await tester.tap(find.text('LinkCube'));
      await tester.pumpAndSettle();
      expect(container.read(currentProfileIdProvider), 3);

      // Compact height (152px) also renders cleanly without overflow.
      await tester.pumpWidget(
        _buildApp(
          container: container,
          navKey: GlobalKey<NavigatorState>(),
          home: const DashboardDensityScope(
            density: DashboardDensity.compact,
            scale: 1.0,
            child: Center(
              child: SizedBox(width: 230, height: 152, child: ProfilesCard()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
