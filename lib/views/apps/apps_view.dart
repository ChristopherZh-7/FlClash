import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../listeners/proxy_picker_sheet.dart';
import '../process_routing/process_flows_sheet.dart';
import '../process_routing/process_rule_form_sheet.dart';
import '../process_routing/service_status_banner.dart';
import 'app_icon_avatar.dart';
import 'app_picker_dialog.dart';

/// Unified ProxyRouter-style Apps hub for Windows (x64 WinDivert + ARM64 Mihomo).
///
/// Manages any installed desktop, Microsoft Store, running, or custom app as a
/// single card with real icons, live Upload / Download / Conns telemetry, and
/// one-click outbound routing, while surfacing unadded AI tools as a compact
/// quick-add section.
class AppsView extends ConsumerStatefulWidget {
  const AppsView({super.key});

  @override
  ConsumerState<AppsView> createState() => _AppsViewState();
}

class _AppsViewState extends ConsumerState<AppsView> {
  late final ScrollController _scrollController;
  final Set<String> _launching = {};
  String _query = '';
  bool _showRecommendations = true;
  Timer? _stats;

  @override
  void initState() {
    super.initState();
    _scrollController = sheetScrollController(context);
    if (system.usesCoreProcessRouting) {
      _stats = Timer.periodic(const Duration(seconds: 2), (_) {
        if (mounted &&
            ref.read(appVisibleProvider) &&
            ref.read(procRouteSnapshotProvider).component == 'appsOnly') {
          unawaited(
            ref.read(procRouteActionProvider.notifier).refreshListenerStats(),
          );
        }
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && system.isWindows) {
        final action = ref.read(procRouteActionProvider.notifier);
        unawaited(action.ensureIconsForRoutedRules());
        unawaited(action.refreshInstalledApps());
        unawaited(action.refreshAiAppsDetection());
        if (system.supportsProcessRouting) {
          unawaited(action.refreshRunningProcesses());
          unawaited(action.syncNow(fetchFlows: true));
        }
      }
    });
  }

  @override
  void dispose() {
    _stats?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openAppPicker() async {
    await showAppPickerDialog(
      context,
      onOpenCustomRule: () => unawaited(_openRuleForm()),
    );
  }

  Future<void> _openRuleForm([ProcessRule? initial]) async {
    await showCenteredDialog<bool>(
      context,
      maxWidth: 560,
      maxHeight: 680,
      fixedHeight: true,
      wrapInNestedPages: false,
      builder: (_) => ProcessRuleFormSheet(initial: initial),
    );
  }

  Future<void> _openFlows() async {
    await showNestedSheet<void>(
      context,
      builder: (_) => const ProcessFlowsSheet(),
    );
  }

  Future<void> _deleteRule(ProcessRule rule) async {
    final appLocalizations = context.appLocalizations;
    final confirmed = await dialogs.showMessage(
      title: appLocalizations.delete,
      message: TextSpan(text: appLocalizations.procDeleteConfirm(rule.name)),
      destructive: true,
    );
    if (confirmed == true) {
      ref.read(procRouteActionProvider.notifier).deleteProcessRule(rule.id);
    }
  }

  Future<void> _pickDedicatedProxy(ProcessRule rule) async {
    final chosen = await showProxyPickerDialog(
      context,
      title: '${rule.name} · ${context.appLocalizations.appsSelectRoute}',
      selectedProxy: rule.targetKind == ProcessTargetKind.proxy
          ? rule.targetValue
          : null,
      allowDefault: true,
      defaultLabel: context.appLocalizations.procTargetDefault,
    );
    if (chosen == null || !mounted) {
      return;
    }
    final action = ref.read(procRouteActionProvider.notifier);
    if (chosen.isEmpty) {
      action.updateRuleTarget(
        rule.id,
        targetKind: ProcessTargetKind.defaultProxy,
      );
    } else {
      action.updateRuleTarget(
        rule.id,
        targetKind: ProcessTargetKind.proxy,
        targetValue: chosen,
      );
    }
  }

  Future<void> _launchRule(ProcessRule rule) async {
    if (_launching.contains(rule.id)) {
      return;
    }
    setState(() => _launching.add(rule.id));
    try {
      await ref.read(procRouteActionProvider.notifier).launchRuleApp(rule);
    } catch (error) {
      if (mounted) {
        dialogs.showBanner(
          context.appLocalizations.aiAppLaunchFailed(
            rule.name,
            compactError(error),
          ),
          level: BannerLevel.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _launching.remove(rule.id));
      }
    }
  }

  void _quickAddRecommendedAiApp(
    AiAppCatalogEntry app,
    AiAppDetectResult? detect,
  ) {
    final action = ref.read(procRouteActionProvider.notifier);
    final installed = ref.read(installedAppsProvider);
    final appProcs = {for (final p in app.processes) p.toLowerCase()};
    final matchedInstalled = installed
        .where(
          (item) =>
              item.processes.any((p) => appProcs.contains(p.toLowerCase())),
        )
        .firstOrNull;
    final mergedProcs = <String>[
      ...app.processes,
      if (matchedInstalled != null) ...matchedInstalled.processes,
    ];
    action.addInstalledApp(
      InstalledApp(
        id: 'ai:${app.id}',
        name: app.name,
        source:
            matchedInstalled?.source ??
            (detect?.targetKind == 'aumid' ? 'store' : 'startMenu'),
        targetKind: detect?.targetKind ?? matchedInstalled?.targetKind ?? 'exe',
        targetValue: detect?.targetValue ?? matchedInstalled?.targetValue ?? '',
        installDir: matchedInstalled?.installDir,
        processes: mergedProcs,
        running: detect?.running ?? matchedInstalled?.running ?? false,
        localIcon: detect?.localIcon ?? matchedInstalled?.localIcon,
      ),
      onFault: app.onFault.toLowerCase() == 'block'
          ? ProcessFaultPolicy.block
          : ProcessFaultPolicy.direct,
      aiAppId: app.id,
    );
  }

  bool _isAiCatalogAlreadyRouted(
    AiAppCatalogEntry app,
    List<ProcessRule> rules,
  ) {
    final appProcs = {for (final p in app.processes) p.toLowerCase()};
    for (final rule in rules) {
      if (rule.aiAppId == app.id) {
        return true;
      }
      if (rule.processes.any(
        (p) => appProcs.contains(p.pattern.toLowerCase()),
      )) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final routing = ref.watch(processRoutingSettingProvider);
    final snapshot = ref.watch(procRouteSnapshotProvider);
    final listenerStats = ref.watch(listenerStatsProvider);
    ref.watch(requestsProvider.select((s) => s.revision));
    final trackers = ref.read(requestsProvider).list;
    final runningProcesses = ref.watch(runningProcessesProvider);
    final installedApps = ref.watch(installedAppsProvider);
    final iconCache = ref.watch(appIconsProvider);
    final aiCatalog = ref.watch(aiAppsCatalogProvider).value ?? const [];
    final aiDetect = ref.watch(aiAppsDetectProvider);
    final customListeners = extraCustomListeners(
      ref.watch(customListenersProvider),
    );
    final action = ref.read(procRouteActionProvider.notifier);

    final runningNames = {
      for (final p in runningProcesses) p.name.toLowerCase(),
    };
    final aiById = {for (final a in aiCatalog) a.id: a};

    final query = _query.trim().toLowerCase();
    final filteredRules = [
      for (final rule in routing.rules)
        if (query.isEmpty ||
            rule.name.toLowerCase().contains(query) ||
            (rule.targetValue?.toLowerCase().contains(query) ?? false) ||
            rule.processes.any((p) => p.pattern.toLowerCase().contains(query)))
          rule,
    ];

    final unaddedAiApps =
        [
          for (final app in aiCatalog)
            if (!_isAiCatalogAlreadyRouted(app, routing.rules)) app,
        ]..sort((a, b) {
          final aInst = aiDetect[a.id]?.installed == true ? 1 : 0;
          final bInst = aiDetect[b.id]?.installed == true ? 1 : 0;
          return bInst.compareTo(aInst);
        });

    final enabledCount = routing.rules.where((r) => r.enabled).length;

    return Scaffold(
      title: appLocalizations.appsHub,
      searchState: AppBarSearchState(
        onSearch: (value) => setState(() => _query = value),
      ),
      iconActions: [
        IconButtonData(
          glyph: AppGlyphs.refresh,
          tooltip: appLocalizations.sync,
          onPressed: system.isWindows
              ? () {
                  unawaited(action.refreshInstalledApps());
                  unawaited(action.refreshAiAppsDetection());
                  if (system.supportsProcessRouting) {
                    unawaited(action.refreshRunningProcesses());
                    unawaited(action.syncNow(fetchFlows: true));
                  }
                }
              : null,
        ),
      ],
      menuItems: [
        if (system.supportsProcessRouting)
          PopupMenuItem(
            glyph: AppGlyphs.split,
            label: appLocalizations.appsCustomRule,
            onPressed: () => unawaited(_openRuleForm()),
          ),
        if (system.usesWinDivertProcessRouting) ...[
          PopupMenuItem(
            glyph: AppGlyphs.connections,
            label: appLocalizations.procFlows,
            onPressed: () => unawaited(_openFlows()),
          ),
          if (snapshot.component == 'notInstalled' ||
              snapshot.component == 'needsUpdate')
            PopupMenuItem(
              section: const PopupMenuSection(),
              glyph: AppGlyphs.cloudDownload,
              label: snapshot.component == 'needsUpdate'
                  ? appLocalizations.procUpdateService
                  : appLocalizations.procInstallService,
              onPressed: () =>
                  unawaited(globalState.safeRun(action.installService)),
            ),
          if (snapshot.component == 'running') ...[
            PopupMenuItem(
              section: const PopupMenuSection(),
              glyph: AppGlyphs.refresh,
              label: appLocalizations.procCleanupFilters,
              onPressed: () =>
                  unawaited(globalState.safeRun(action.cleanupFilters)),
            ),
            PopupMenuItem(
              danger: true,
              glyph: AppGlyphs.delete,
              label: appLocalizations.procUninstallService,
              onPressed: () =>
                  unawaited(globalState.safeRun(action.uninstallService)),
            ),
          ],
        ] else if (system.isWindowsArm64)
          PopupMenuItem(
            danger: true,
            glyph: AppGlyphs.delete,
            label: appLocalizations.procUninstallService,
            onPressed: () =>
                unawaited(globalState.safeRun(action.uninstallService)),
          ),
      ],
      primaryAction: system.supportsProcessRouting
          ? IconButtonData(
              glyph: AppGlyphs.add,
              tooltip: appLocalizations.appsAdd,
              onPressed: () => unawaited(_openAppPicker()),
            )
          : null,
      body: Builder(
        builder: (context) => SingleChildScrollView(
          controller: _scrollController,
          padding: EdgeInsets.fromLTRB(
            16,
            context.contentTopPadding,
            16,
            24 + context.bottomInset,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              // 1. Compact master routing bar
              if (system.supportsProcessRouting)
                Card(
                  radius: AppCorner.xl,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  child: Row(
                    spacing: 12,
                    children: [
                      DecoratedBox(
                        decoration: ShapeDecoration(
                          color:
                              routing.enabled &&
                                  (snapshot.component == 'running' ||
                                      snapshot.component == 'appsOnly')
                              ? colorScheme.success
                              : colorScheme.outline,
                          shape: AppShape.full,
                        ),
                        child: const SizedBox(width: 8, height: 8),
                      ),
                      Expanded(
                        child: Row(
                          spacing: 8,
                          children: [
                            Text(
                              appLocalizations.procMasterSwitch,
                              style: AppTextStyle.body.of(
                                context,
                                emphasized: true,
                              ),
                            ),
                            TonalChip(
                              label: isZh
                                  ? '$enabledCount / ${routing.rules.length} 启用'
                                  : '$enabledCount / ${routing.rules.length} active',
                              color: colorScheme.surfaceContainerHighest,
                              foregroundColor: colorScheme.onSurfaceVariant,
                            ),
                            if (system.usesCoreProcessRouting &&
                                ref.watch(
                                  patchClashConfigProvider.select(
                                    (s) => s.tun.enable,
                                  ),
                                ))
                              TonalChip(
                                label: 'TUN',
                                color: colorScheme.primaryContainer,
                                foregroundColor: colorScheme.onPrimaryContainer,
                              ),
                          ],
                        ),
                      ),
                      Switch(
                        value: routing.enabled,
                        semanticLabel: appLocalizations.procMasterSwitch,
                        onChanged: action.setMasterEnabled,
                      ),
                    ],
                  ),
                ),

              // 2. Process routing status
              const ProcServiceBanner(),

              // 3. Routed Apps Card Grid (ProxyRouter layout)
              if (filteredRules.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 14,
                    children: [
                      NullStatus(
                        illustration: NullStatusIllustration.apps,
                        label: appLocalizations.appsEmpty,
                      ),
                      if (system.supportsProcessRouting)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: () => unawaited(_openAppPicker()),
                              icon: const GlyphIcon(
                                AppGlyphs.add,
                                fill: 1,
                                size: 18,
                              ),
                              label: Text(appLocalizations.appsAdd),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => unawaited(_openRuleForm()),
                              icon: const GlyphIcon(AppGlyphs.split, size: 16),
                              label: Text(appLocalizations.appsCustomRule),
                            ),
                          ],
                        ),
                    ],
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    const gap = 12.0;
                    final columns = constraints.maxWidth >= 960
                        ? 3
                        : constraints.maxWidth >= 600
                        ? 2
                        : 1;
                    final cardWidth =
                        (constraints.maxWidth - gap * (columns - 1)) / columns;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final rule in filteredRules)
                          SizedBox(
                            width: cardWidth,
                            child: _RoutedAppCard(
                              rule: rule,
                              masterEnabled: routing.enabled,
                              snapshot: snapshot,
                              stats: computeAppTrafficStats(
                                rule,
                                snapshot: snapshot,
                                trackers: trackers,
                                listener:
                                    listenerStats[hiddenProcessListenerName(
                                      rule.id,
                                    )],
                              ),
                              isRunning: rule.processes.any(
                                (p) => runningNames.contains(
                                  basenameOfWindowsPath(
                                    p.pattern,
                                  ).toLowerCase(),
                                ),
                              ),
                              localIcon: () {
                                final target = action.resolveAppTargetForRule(
                                  rule,
                                  installedApps: installedApps,
                                  aiDetect: aiDetect,
                                );
                                if (target == null) {
                                  return null;
                                }
                                return iconCache[appIconKeyFor(
                                  target.targetKind,
                                  target.targetValue,
                                )];
                              }(),
                              fallbackSvg: rule.aiAppId != null
                                  ? aiById[rule.aiAppId!]?.icon
                                  : null,
                              canLaunch:
                                  action.resolveAppTargetForRule(
                                    rule,
                                    installedApps: installedApps,
                                    aiDetect: aiDetect,
                                  ) !=
                                  null,
                              isLaunching: _launching.contains(rule.id),
                              customListeners: customListeners,
                              onPickProxy: () =>
                                  unawaited(_pickDedicatedProxy(rule)),
                              onEdit: () => unawaited(_openRuleForm(rule)),
                              onDelete: () => unawaited(_deleteRule(rule)),
                              onLaunch: () => unawaited(_launchRule(rule)),
                            ),
                          ),
                      ],
                    );
                  },
                ),

              // 4. Collapsible Recommended AI Apps strip (only unadded items)
              if (query.isEmpty && unaddedAiApps.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: PressSurface(
                    fill: const Color(0x00000000),
                    shape: AppShape.md,
                    onPressed: () => setState(
                      () => _showRecommendations = !_showRecommendations,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      child: Row(
                        spacing: 8,
                        children: [
                          GlyphIcon(
                            AppGlyphs.sparkle,
                            size: 16,
                            color: colorScheme.primary,
                          ),
                          Expanded(
                            child: Text(
                              '${appLocalizations.appsRecommended} (${unaddedAiApps.length})',
                              style: AppTextStyle.subheadline.of(
                                context,
                                emphasized: true,
                              ),
                            ),
                          ),
                          GlyphIcon(
                            _showRecommendations
                                ? AppGlyphs.chevronUp
                                : AppGlyphs.chevronDown,
                            size: 16,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_showRecommendations)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 10.0;
                      final columns = constraints.maxWidth >= 960
                          ? 3
                          : constraints.maxWidth >= 560
                          ? 2
                          : 1;
                      final cardWidth =
                          (constraints.maxWidth - gap * (columns - 1)) /
                          columns;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final app in unaddedAiApps)
                            SizedBox(
                              width: cardWidth,
                              child: _RecommendedAiTile(
                                app: app,
                                detect: aiDetect[app.id],
                                onAdd: () => _quickAddRecommendedAiApp(
                                  app,
                                  aiDetect[app.id],
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RoutedAppCard extends ConsumerWidget {
  final ProcessRule rule;
  final bool masterEnabled;
  final ProcSyncSnapshot snapshot;
  final AppTrafficStats stats;
  final bool isRunning;
  final String? localIcon;
  final String? fallbackSvg;
  final bool canLaunch;
  final bool isLaunching;
  final List<CustomListener> customListeners;
  final VoidCallback onPickProxy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onLaunch;

  const _RoutedAppCard({
    required this.rule,
    required this.masterEnabled,
    required this.snapshot,
    required this.stats,
    required this.isRunning,
    required this.localIcon,
    required this.fallbackSvg,
    required this.canLaunch,
    required this.isLaunching,
    required this.customListeners,
    required this.onPickProxy,
    required this.onEdit,
    required this.onDelete,
    required this.onLaunch,
  });

  String _targetLabel(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return switch (rule.targetKind) {
      ProcessTargetKind.defaultProxy => appLocalizations.procTargetDefault,
      ProcessTargetKind.direct => appLocalizations.procTargetDirect,
      ProcessTargetKind.block => appLocalizations.procTargetBlock,
      ProcessTargetKind.proxy =>
        rule.targetValue?.isNotEmpty == true
            ? rule.targetValue!
            : appLocalizations.procTargetProxy,
      ProcessTargetKind.listener => () {
        final found = customListeners
            .where((item) => item.id == rule.targetValue)
            .firstOrNull;
        return found != null
            ? '${found.name} (:${found.port})'
            : appLocalizations.procTargetListener;
      }(),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final action = ref.read(procRouteActionProvider.notifier);

    final active =
        masterEnabled &&
        rule.enabled &&
        (snapshot.component == 'appsOnly' || snapshot.component == 'running');
    final isBlock = rule.targetKind == ProcessTargetKind.block;
    final isDirect = rule.targetKind == ProcessTargetKind.direct;

    final routeFill = !rule.enabled
        ? colorScheme.surfaceContainerHigh
        : isBlock
        ? colorScheme.errorContainer
        : isDirect
        ? colorScheme.surfaceContainerHighest
        : colorScheme.primaryContainer;
    final routeFg = !rule.enabled
        ? colorScheme.onSurfaceVariant
        : isBlock
        ? colorScheme.onErrorContainer
        : isDirect
        ? colorScheme.onSurface
        : colorScheme.onPrimaryContainer;

    final processTooltip = rule.processes.map((p) => p.pattern).join('\n');

    return Opacity(
      opacity: rule.enabled ? 1.0 : 0.72,
      child: Card(
        radius: AppCorner.xl,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            // 1. Header: App icon + name + running dot + edit/delete/switch
            Row(
              spacing: 10,
              children: [
                AppIconAvatar(
                  name: rule.name,
                  localIcon: localIcon,
                  fallbackSvg: fallbackSvg,
                  size: 38,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Row(
                        spacing: 6,
                        children: [
                          Flexible(
                            child: Text(
                              rule.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyle.subheadline.of(
                                context,
                                emphasized: true,
                              ),
                            ),
                          ),
                          if (isRunning)
                            DecoratedBox(
                              decoration: ShapeDecoration(
                                color: colorScheme.success,
                                shape: AppShape.full,
                              ),
                              child: const SizedBox(width: 7, height: 7),
                            ),
                        ],
                      ),
                      Tooltip(
                        message: processTooltip,
                        child: Text(
                          isZh
                              ? '${rule.processes.length} 个进程${active ? ' · 生效中' : ''}'
                              : '${rule.processes.length} ${rule.processes.length == 1 ? 'proc' : 'procs'}${active ? ' · Active' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.caption1
                              .of(context)
                              .copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: appLocalizations.edit,
                  icon: const GlyphIcon(AppGlyphs.edit, size: 16),
                  onPressed: onEdit,
                ),
                IconButton(
                  tooltip: appLocalizations.delete,
                  icon: GlyphIcon(
                    AppGlyphs.delete,
                    size: 16,
                    color: colorScheme.error,
                  ),
                  onPressed: onDelete,
                ),
                Switch(
                  value: rule.enabled,
                  semanticLabel: rule.name,
                  onChanged: system.supportsProcessRouting
                      ? (value) => action.toggleProcessRule(rule.id, value)
                      : null,
                ),
              ],
            ),

            // 2. ProxyRouter-style 3-column live telemetry: Upload / Download / Conns
            Row(
              children: [
                Expanded(
                  child: _MetricColumn(
                    value: stats.uploadBytes.traffic.show,
                    label: appLocalizations.appsUpload,
                  ),
                ),
                Expanded(
                  child: _MetricColumn(
                    value: stats.downloadBytes.traffic.show,
                    label: appLocalizations.appsDownload,
                  ),
                ),
                Expanded(
                  child: _MetricColumn(
                    value: '${stats.connections}',
                    label: appLocalizations.appsConns,
                  ),
                ),
              ],
            ),

            // 3. Direct 1-click Outbound Route Dropdown Pill
            PopupAnchor(
              targetBuilder: (open) => PressSurface(
                fill: routeFill,
                shape: AppShape.lg,
                onPressed: system.supportsProcessRouting ? open : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    spacing: 8,
                    children: [
                      GlyphIcon(
                        isBlock
                            ? AppGlyphs.close
                            : isDirect
                            ? AppGlyphs.split
                            : AppGlyphs.proxies,
                        size: 15,
                        color: routeFg,
                      ),
                      Expanded(
                        child: Text(
                          _targetLabel(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.footnote
                              .of(context, emphasized: true)
                              .copyWith(color: routeFg),
                        ),
                      ),
                      GlyphIcon(
                        AppGlyphs.chevronDown,
                        size: 14,
                        color: routeFg,
                      ),
                    ],
                  ),
                ),
              ),
              popupBuilder: (_) => PopupMenu(
                items: [
                  PopupMenuItem(
                    glyph: AppGlyphs.proxies,
                    label: appLocalizations.procTargetDefault,
                    checked: rule.targetKind == ProcessTargetKind.defaultProxy,
                    onPressed: () => action.updateRuleTarget(
                      rule.id,
                      targetKind: ProcessTargetKind.defaultProxy,
                    ),
                  ),
                  PopupMenuItem(
                    glyph: AppGlyphs.nodeGroup,
                    label:
                        rule.targetKind == ProcessTargetKind.proxy &&
                            rule.targetValue?.isNotEmpty == true
                        ? '${appLocalizations.procTargetProxy}: ${rule.targetValue}'
                        : '${appLocalizations.procTargetProxy}…',
                    checked: rule.targetKind == ProcessTargetKind.proxy,
                    onPressed: onPickProxy,
                  ),
                  for (final listener in customListeners)
                    PopupMenuItem(
                      section: listener == customListeners.first
                          ? const PopupMenuSection()
                          : null,
                      glyph: AppGlyphs.connections,
                      label: '${listener.name} (:${listener.port})',
                      checked:
                          rule.targetKind == ProcessTargetKind.listener &&
                          rule.targetValue == listener.id,
                      onPressed: () => action.updateRuleTarget(
                        rule.id,
                        targetKind: ProcessTargetKind.listener,
                        targetValue: listener.id,
                      ),
                    ),
                  PopupMenuItem(
                    section: const PopupMenuSection(),
                    glyph: AppGlyphs.split,
                    label: appLocalizations.procTargetDirect,
                    checked: rule.targetKind == ProcessTargetKind.direct,
                    onPressed: () => action.updateRuleTarget(
                      rule.id,
                      targetKind: ProcessTargetKind.direct,
                    ),
                  ),
                  PopupMenuItem(
                    danger: true,
                    glyph: AppGlyphs.close,
                    label: appLocalizations.procTargetBlock,
                    checked: rule.targetKind == ProcessTargetKind.block,
                    onPressed: () => action.updateRuleTarget(
                      rule.id,
                      targetKind: ProcessTargetKind.block,
                    ),
                  ),
                ],
              ),
            ),

            // 4. Secondary pill strip: Fault policy toggle + Quick Launch/Focus
            Row(
              spacing: 8,
              children: [
                if (!system.usesCoreProcessRouting)
                  Expanded(
                    child: PressSurface(
                      fill: colorScheme.surfaceContainerHigh,
                      shape: AppShape.lg,
                      onPressed: system.supportsProcessRouting
                          ? () => action.toggleRuleFaultPolicy(rule.id)
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        child: Row(
                          spacing: 6,
                          children: [
                            GlyphIcon(
                              rule.onFault == ProcessFaultPolicy.block
                                  ? AppGlyphs.warning
                                  : AppGlyphs.checkCircle,
                              size: 13,
                              color: rule.onFault == ProcessFaultPolicy.block
                                  ? colorScheme.warning
                                  : colorScheme.onSurfaceVariant,
                            ),
                            Expanded(
                              child: Text(
                                rule.onFault == ProcessFaultPolicy.block
                                    ? appLocalizations.procFaultBlock
                                    : appLocalizations.procFaultDirect,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyle.caption1
                                    .of(context, emphasized: true)
                                    .copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (canLaunch)
                  PressSurface(
                    fill: colorScheme.surfaceContainerHigh,
                    shape: AppShape.lg,
                    onPressed: isLaunching || !system.supportsProcessRouting
                        ? null
                        : onLaunch,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 4,
                        children: [
                          if (isLaunching)
                            const ActivityIndicator(size: 13)
                          else
                            GlyphIcon(
                              AppGlyphs.openExternal,
                              size: 13,
                              color: colorScheme.primary,
                            ),
                          Text(
                            isRunning
                                ? appLocalizations.aiAppRunning
                                : appLocalizations.aiAppLaunch,
                            style: AppTextStyle.caption1
                                .of(context, emphasized: true)
                                .copyWith(color: colorScheme.primary),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  final String value;
  final String label;

  const _MetricColumn({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle.subheadline.of(context, emphasized: true),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle.caption1
              .of(context)
              .copyWith(color: colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _RecommendedAiTile extends StatelessWidget {
  final AiAppCatalogEntry app;
  final AiAppDetectResult? detect;
  final VoidCallback onAdd;

  const _RecommendedAiTile({
    required this.app,
    required this.detect,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final installed = detect?.installed ?? false;
    final running = detect?.running ?? false;

    return Card(
      radius: AppCorner.lg,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        spacing: 10,
        children: [
          AppIconAvatar(
            name: app.name,
            localIcon: detect?.localIcon,
            fallbackSvg: app.icon,
            size: 34,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Row(
                  spacing: 6,
                  children: [
                    Flexible(
                      child: Text(
                        app.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.subheadline.of(
                          context,
                          emphasized: true,
                        ),
                      ),
                    ),
                    if (running)
                      DecoratedBox(
                        decoration: ShapeDecoration(
                          color: colorScheme.success,
                          shape: AppShape.full,
                        ),
                        child: const SizedBox(width: 7, height: 7),
                      ),
                  ],
                ),
                Text(
                  installed
                      ? app.processes.join(', ')
                      : appLocalizations.aiAppNotInstalled,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.caption1
                      .of(context)
                      .copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (installed)
            FilledButton(
              onPressed: system.supportsProcessRouting ? onAdd : null,
              child: Text(appLocalizations.add),
            )
          else
            OutlinedButton(
              onPressed: () => unawaited(
                launchUrl(
                  Uri.parse(app.downloadUrl),
                  mode: LaunchMode.externalApplication,
                ),
              ),
              child: Text(appLocalizations.aiAppDownload),
            ),
        ],
      ),
    );
  }
}
