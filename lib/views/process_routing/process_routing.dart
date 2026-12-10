import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'process_entry_badge.dart';
import 'process_flows_sheet.dart';
import 'process_rule_form_sheet.dart';
import 'service_status_banner.dart';

class ProcessRoutingView extends ConsumerStatefulWidget {
  const ProcessRoutingView({super.key});

  @override
  ConsumerState<ProcessRoutingView> createState() => _ProcessRoutingViewState();
}

class _ProcessRoutingViewState extends ConsumerState<ProcessRoutingView> {
  late final ScrollController _scrollController;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _scrollController = sheetScrollController(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && system.supportsProcessRouting) {
        final action = ref.read(procRouteActionProvider.notifier);
        unawaited(action.refreshRunningProcesses());
        unawaited(action.syncNow(fetchFlows: true));
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openForm([ProcessRule? initial]) async {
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

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final routing = ref.watch(processRoutingSettingProvider);
    final snapshot = ref.watch(procRouteSnapshotProvider);
    final action = ref.read(procRouteActionProvider.notifier);

    final query = _query.trim().toLowerCase();
    final filtered = [
      for (final rule in routing.rules)
        if (query.isEmpty ||
            rule.name.toLowerCase().contains(query) ||
            rule.processes.any((p) => p.pattern.toLowerCase().contains(query)))
          rule,
    ];

    return Scaffold(
      title: appLocalizations.processRouting,
      searchState: AppBarSearchState(
        onSearch: (value) => setState(() => _query = value),
      ),
      menuItems: system.usesWinDivertProcessRouting
          ? [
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
            ]
          : system.usesTunProcessRouting
          ? [
              if (snapshot.component != 'running')
                PopupMenuItem(
                  glyph: AppGlyphs.vpn,
                  label: appLocalizations.procEnableTun,
                  onPressed: () => unawaited(
                    globalState.safeRun(action.enableTunForProcessRouting),
                  ),
                ),
              PopupMenuItem(
                danger: true,
                glyph: AppGlyphs.delete,
                label: appLocalizations.procUninstallService,
                onPressed: () =>
                    unawaited(globalState.safeRun(action.uninstallService)),
              ),
            ]
          : system.isWindowsArm64
          ? [
              PopupMenuItem(
                danger: true,
                glyph: AppGlyphs.delete,
                label: appLocalizations.procUninstallService,
                onPressed: () =>
                    unawaited(globalState.safeRun(action.uninstallService)),
              ),
            ]
          : const [],
      primaryAction: system.supportsProcessRouting
          ? IconButtonData(
              glyph: AppGlyphs.add,
              tooltip: appLocalizations.procAddRule,
              onPressed: () => unawaited(_openForm()),
            )
          : null,
      body: Builder(
        builder: (context) {
          final items = <Widget>[
            if (system.supportsProcessRouting)
              Card(
                radius: AppCorner.xl,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Text(
                        appLocalizations.procMasterSwitch,
                        style: AppTextStyle.body.of(context, emphasized: true),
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
            const ProcServiceBanner(),
            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 16,
                  children: [
                    NullStatus(
                      illustration: NullStatusIllustration.apps,
                      label: appLocalizations.procEmpty,
                    ),
                    if (system.supportsProcessRouting)
                      FilledButton.icon(
                        onPressed: () => unawaited(_openForm()),
                        icon: const GlyphIcon(AppGlyphs.add, fill: 1, size: 18),
                        label: Text(appLocalizations.procAddRule),
                      ),
                  ],
                ),
              )
            else
              for (final rule in filtered)
                _ProcessRuleCard(
                  rule: rule,
                  masterEnabled: routing.enabled,
                  snapshot: snapshot,
                  onEdit: () => unawaited(_openForm(rule)),
                  onDelete: () => unawaited(_deleteRule(rule)),
                ),
          ];
          return PrismListView(
            controller: _scrollController,
            itemCount: items.length,
            padding: EdgeInsets.fromLTRB(
              16,
              context.contentTopPadding,
              16,
              24 + context.bottomInset,
            ),
            itemBuilder: (_, index) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: items[index],
            ),
          );
        },
      ),
    );
  }
}

class _ProcessRuleCard extends ConsumerStatefulWidget {
  final ProcessRule rule;
  final bool masterEnabled;
  final ProcSyncSnapshot snapshot;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProcessRuleCard({
    required this.rule,
    required this.masterEnabled,
    required this.snapshot,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  ConsumerState<_ProcessRuleCard> createState() => _ProcessRuleCardState();
}

class _ProcessRuleCardState extends ConsumerState<_ProcessRuleCard> {
  bool _showLearned = false;

  String _targetLabel(BuildContext context, List<CustomListener> listeners) {
    final appLocalizations = context.appLocalizations;
    final rule = widget.rule;
    return switch (rule.targetKind) {
      ProcessTargetKind.defaultProxy => appLocalizations.procTargetDefault,
      ProcessTargetKind.direct => appLocalizations.procTargetDirect,
      ProcessTargetKind.block => appLocalizations.procTargetBlock,
      ProcessTargetKind.proxy =>
        rule.targetValue?.isNotEmpty == true
            ? rule.targetValue!
            : appLocalizations.procTargetProxy,
      ProcessTargetKind.listener => () {
        final found = listeners
            .where((item) => item.id == rule.targetValue)
            .firstOrNull;
        return found != null
            ? '${found.name} (:${found.port})'
            : appLocalizations.procTargetListener;
      }(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final action = ref.read(procRouteActionProvider.notifier);
    final customListeners = ref.watch(customListenersProvider);
    final rule = widget.rule;
    final rate = widget.snapshot.ruleRates[rule.id];
    final active =
        widget.masterEnabled &&
        rule.enabled &&
        widget.snapshot.component == 'running';
    final confirmed = active && widget.snapshot.confirmed;

    return Card(
      radius: AppCorner.xl,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 8,
            children: [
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
                            style: AppTextStyle.title3.of(
                              context,
                              emphasized: true,
                            ),
                          ),
                        ),
                        if (rule.aiAppId != null)
                          TonalChip(
                            label: appLocalizations.aiApps,
                            color: colorScheme.primaryContainer,
                            foregroundColor: colorScheme.onPrimaryContainer,
                          ),
                      ],
                    ),
                    Text(
                      _targetLabel(context, customListeners),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.footnote
                          .of(context)
                          .copyWith(color: colorScheme.primary),
                    ),
                  ],
                ),
              ),
              if (active)
                TonalChip(
                  label: confirmed
                      ? appLocalizations.procConfirmed
                      : appLocalizations.procPending,
                  color: confirmed
                      ? colorScheme.successContainer
                      : colorScheme.warningContainer,
                  foregroundColor: confirmed
                      ? colorScheme.onSuccessContainer
                      : colorScheme.onWarningContainer,
                ),
              if (rule.onFault == ProcessFaultPolicy.block)
                TonalChip(
                  label: 'WFP',
                  color: colorScheme.warningContainer,
                  foregroundColor: colorScheme.onWarningContainer,
                ),
              Switch(
                value: rule.enabled,
                semanticLabel: rule.name,
                onChanged: system.supportsProcessRouting
                    ? (value) => action.toggleProcessRule(rule.id, value)
                    : null,
              ),
              IconButton(
                tooltip: appLocalizations.edit,
                icon: const GlyphIcon(AppGlyphs.edit, size: 18),
                onPressed: widget.onEdit,
              ),
              IconButton(
                tooltip: appLocalizations.delete,
                icon: GlyphIcon(
                  AppGlyphs.delete,
                  size: 18,
                  color: colorScheme.error,
                ),
                onPressed: widget.onDelete,
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in rule.processes) ProcessEntryTag(entry: entry),
            ],
          ),
          if (rate != null && (rate.upBps > 0 || rate.downBps > 0))
            Text(
              '↑ ${rate.upBps.traffic.show}/s   ↓ ${rate.downBps.traffic.show}/s',
              style: AppTextStyle.caption1
                  .of(context)
                  .copyWith(color: colorScheme.onSurfaceVariant),
            ),
          if (rule.learnedPaths.isNotEmpty) ...[
            const Divider(height: 1),
            PressSurface(
              fill: const Color(0x00000000),
              shape: AppShape.md,
              onPressed: () => setState(() => _showLearned = !_showLearned),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${appLocalizations.procLearnedPaths} (${rule.learnedPaths.length})',
                      style: AppTextStyle.caption1
                          .of(context, emphasized: true)
                          .copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    GlyphIcon(
                      _showLearned
                          ? AppGlyphs.chevronUp
                          : AppGlyphs.chevronDown,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            if (_showLearned)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final path in rule.learnedPaths)
                    Chip(
                      label: path,
                      onDeleted: () => action.removeLearnedPath(rule.id, path),
                    ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
