import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../listeners/proxy_picker_sheet.dart';
import '../process_routing/service_status_banner.dart';

class AiAppsView extends ConsumerStatefulWidget {
  const AiAppsView({super.key});

  @override
  ConsumerState<AiAppsView> createState() => _AiAppsViewState();
}

class _AiAppsViewState extends ConsumerState<AiAppsView> {
  late final ScrollController _scrollController;
  final Set<String> _launching = {};

  @override
  void initState() {
    super.initState();
    _scrollController = sheetScrollController(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && system.isWindows) {
        final action = ref.read(procRouteActionProvider.notifier);
        unawaited(action.refreshAiAppsDetection());
        if (system.supportsProcessRouting) {
          unawaited(action.syncNow(fetchFlows: true));
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<bool> _resolveConflictsAndDisconnect(
    AiAppCatalogEntry app,
    AiAppDetectResult? detect,
  ) async {
    final appLocalizations = context.appLocalizations;
    final action = ref.read(procRouteActionProvider.notifier);
    final rules = ref.read(processRoutingSettingProvider).rules;
    final conflicts = findAiAppConflicts(rules, app);
    if (conflicts.isNotEmpty) {
      final names = conflicts.map((r) => r.name).join(', ');
      final ok = await dialogs.showMessage(
        title: appLocalizations.aiAppConflictTitle,
        message: TextSpan(
          text: appLocalizations.aiAppConflictMessage(names, app.name),
        ),
      );
      if (ok != true) {
        return false;
      }
      action.disableManualRules([for (final r in conflicts) r.id]);
    }
    if (detect?.running == true) {
      final ok = await dialogs.showMessage(
        title: appLocalizations.aiAppDisconnectTitle,
        message: TextSpan(
          text: appLocalizations.aiAppDisconnectMessage(app.name),
        ),
      );
      if (ok != true) {
        return false;
      }
    }
    return true;
  }

  Future<void> _toggleApp(
    AiAppCatalogEntry app,
    AiAppDetectResult? detect,
    bool enabled,
  ) async {
    final action = ref.read(procRouteActionProvider.notifier);
    if (!enabled) {
      action.setAiAppEnabled(app, false);
      return;
    }
    final proceed = await _resolveConflictsAndDisconnect(app, detect);
    if (!proceed || !mounted) {
      return;
    }
    action.setAiAppEnabled(app, true);
    if (!ref.read(processRoutingSettingProvider).enabled) {
      action.setMasterEnabled(true);
    }
  }

  Future<void> _launchApp(
    AiAppCatalogEntry app,
    AiAppDetectResult? detect,
  ) async {
    if (_launching.contains(app.id)) {
      return;
    }
    final existing = ref
        .read(procRouteActionProvider.notifier)
        .ruleForAiApp(app.id);
    if (existing == null || !existing.enabled) {
      final proceed = await _resolveConflictsAndDisconnect(app, detect);
      if (!proceed || !mounted) {
        return;
      }
    }
    setState(() => _launching.add(app.id));
    try {
      await ref.read(procRouteActionProvider.notifier).launchAiApp(app);
    } catch (error) {
      if (mounted) {
        dialogs.showBanner(
          context.appLocalizations.aiAppLaunchFailed(
            app.name,
            compactError(error),
          ),
          level: BannerLevel.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _launching.remove(app.id));
      }
    }
  }

  Future<void> _pickProxy(AiAppCatalogEntry app, String? currentProxy) async {
    final chosen = await showProxyPickerDialog(
      context,
      title: '${app.name} · ${context.appLocalizations.aiAppSelectProxy}',
      selectedProxy: currentProxy,
      allowDefault: true,
      defaultLabel: context.appLocalizations.procTargetDefault,
    );
    if (chosen != null && mounted) {
      ref
          .read(procRouteActionProvider.notifier)
          .setAiAppProxy(app, chosen.isEmpty ? null : chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final catalogAsync = ref.watch(aiAppsCatalogProvider);
    final detectMap = ref.watch(aiAppsDetectProvider);
    final routing = ref.watch(processRoutingSettingProvider);
    final action = ref.read(procRouteActionProvider.notifier);

    return Scaffold(
      title: appLocalizations.aiApps,
      iconActions: [
        IconButtonData(
          glyph: AppGlyphs.refresh,
          tooltip: appLocalizations.sync,
          onPressed: system.isWindows
              ? () {
                  unawaited(action.refreshAiAppsDetection());
                  if (system.supportsProcessRouting) {
                    unawaited(action.syncNow(fetchFlows: true));
                  }
                }
              : null,
        ),
      ],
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
            spacing: 16,
            children: [
              const ProcServiceBanner(),
              catalogAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: ActivityIndicator.page()),
                ),
                error: (error, _) => Center(
                  child: Text(
                    compactError(error),
                    style: AppTextStyle.body
                        .of(context)
                        .copyWith(color: context.colorScheme.error),
                  ),
                ),
                data: (catalog) => LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 760 ? 2 : 1;
                    const gap = 12.0;
                    final cardWidth = columns == 1
                        ? constraints.maxWidth
                        : (constraints.maxWidth - gap) / 2;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final app in catalog)
                          SizedBox(
                            width: cardWidth,
                            child: _AiAppCard(
                              app: app,
                              detect: detectMap[app.id],
                              rule: routing.rules
                                  .where((r) => r.aiAppId == app.id)
                                  .firstOrNull,
                              masterEnabled: routing.enabled,
                              isLaunching: _launching.contains(app.id),
                              onToggle: (value) => unawaited(
                                _toggleApp(app, detectMap[app.id], value),
                              ),
                              onPickProxy: (current) =>
                                  unawaited(_pickProxy(app, current)),
                              onLaunch: () =>
                                  unawaited(_launchApp(app, detectMap[app.id])),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AiAppCard extends ConsumerWidget {
  final AiAppCatalogEntry app;
  final AiAppDetectResult? detect;
  final ProcessRule? rule;
  final bool masterEnabled;
  final bool isLaunching;
  final ValueChanged<bool> onToggle;
  final ValueChanged<String?> onPickProxy;
  final VoidCallback onLaunch;

  const _AiAppCard({
    required this.app,
    required this.detect,
    required this.rule,
    required this.masterEnabled,
    required this.isLaunching,
    required this.onToggle,
    required this.onPickProxy,
    required this.onLaunch,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final action = ref.read(procRouteActionProvider.notifier);
    final snapshot = ref.watch(procRouteSnapshotProvider);
    final groups = ref.watch(groupsProvider);
    final selectedMap = ref.watch(selectedMapProvider);
    final delayMap = ref.watch(delayDataSourceProvider);

    final installed = detect?.installed ?? false;
    final running = detect?.running ?? false;
    final ruleEnabled = rule?.enabled ?? false;
    final active =
        masterEnabled &&
        ruleEnabled &&
        (snapshot.component == 'appsOnly' || snapshot.component == 'running');

    final selectedProxy = rule?.targetKind == ProcessTargetKind.proxy
        ? rule?.targetValue
        : null;
    final effectiveProxy = selectedProxy ?? action.resolveDefaultProxyTarget();
    final resolvedLeaf = effectiveProxy != null
        ? computeRealSelectedProxyState(
            effectiveProxy,
            groups: groups,
            selectedMap: selectedMap,
          ).proxyName
        : '';
    final int? delay = resolvedLeaf.isNotEmpty
        ? (delayMap[app.testUrl]?[resolvedLeaf])
        : null;
    final testKey = 'aiapp:${app.id}';
    final isTesting = ref.watch(
      procRouteTestingKeysProvider.select((keys) => keys.contains(testKey)),
    );

    final dotColor = switch ((active, running, installed)) {
      (true, true, _) => colorScheme.success,
      (true, false, _) => colorScheme.primary,
      (false, true, _) => colorScheme.success,
      (false, _, false) => colorScheme.outline,
      _ => colorScheme.onSurfaceVariant,
    };

    final statusLabel = switch ((installed, active, running)) {
      (false, _, _) => appLocalizations.aiAppNotInstalled,
      (true, true, true) =>
        '${appLocalizations.aiAppRunning} · ${appLocalizations.aiAppProxyActive}',
      (true, true, false) => appLocalizations.aiAppProxyActive,
      (true, false, true) => appLocalizations.aiAppRunning,
      (true, false, false) => appLocalizations.aiAppProxyInactive,
    };

    return Card(
      radius: AppCorner.xl,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            spacing: 12,
            children: [
              _AppIcon(localIcon: detect?.localIcon, fallbackSvg: app.icon),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Row(
                      spacing: 8,
                      children: [
                        Flexible(
                          child: Text(
                            app.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.title3.of(
                              context,
                              emphasized: true,
                            ),
                          ),
                        ),
                        DecoratedBox(
                          decoration: ShapeDecoration(
                            color: dotColor,
                            shape: AppShape.full,
                          ),
                          child: const SizedBox(width: 8, height: 8),
                        ),
                      ],
                    ),
                    Text(
                      statusLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.caption1
                          .of(context)
                          .copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Switch(
                value: ruleEnabled,
                semanticLabel: app.name,
                onChanged: system.supportsProcessRouting ? onToggle : null,
              ),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: PressSurface(
                  fill: colorScheme.surfaceContainerHigh,
                  shape: AppShape.lg,
                  onPressed: () => onPickProxy(selectedProxy),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      spacing: 6,
                      children: [
                        const GlyphIcon(AppGlyphs.proxies, size: 15),
                        Expanded(
                          child: Text(
                            selectedProxy?.isNotEmpty == true
                                ? selectedProxy!
                                : appLocalizations.procTargetDefault,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.subheadline.of(
                              context,
                              emphasized: true,
                            ),
                          ),
                        ),
                        const GlyphIcon(AppGlyphs.chevronDown, size: 14),
                      ],
                    ),
                  ),
                ),
              ),
              PressSurface(
                fill: colorScheme.surfaceContainerHigh,
                shape: AppShape.lg,
                onPressed: effectiveProxy == null
                    ? null
                    : () => unawaited(
                        action.testProxyDelay(
                          proxyName: effectiveProxy,
                          testUrl: app.testUrl,
                          trackingKey: testKey,
                        ),
                      ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      if (isTesting)
                        const ActivityIndicator(size: 14)
                      else
                        Text(
                          switch (delay) {
                            null || 0 => '--',
                            < 0 => 'Timeout',
                            final ms => '$ms ms',
                          },
                          style: AppTextStyle.footnote
                              .of(context, emphasized: true)
                              .copyWith(
                                color:
                                    colorScheme.delayColor(delay) ??
                                    colorScheme.onSurfaceVariant,
                              ),
                        ),
                      const GlyphIcon(AppGlyphs.refresh, size: 14),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  app.processes.join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.caption1
                      .of(context)
                      .copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ),
              if (installed)
                FilledButton.icon(
                  onPressed: isLaunching || !system.supportsProcessRouting
                      ? null
                      : onLaunch,
                  icon: isLaunching
                      ? const ActivityIndicator(size: 16)
                      : const GlyphIcon(
                          AppGlyphs.openExternal,
                          fill: 1,
                          size: 16,
                        ),
                  label: Text(
                    running
                        ? appLocalizations.aiAppRunning
                        : appLocalizations.aiAppLaunch,
                  ),
                )
              else
                OutlinedButton.icon(
                  onPressed: () => unawaited(
                    launchUrl(
                      Uri.parse(app.downloadUrl),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                  icon: const GlyphIcon(AppGlyphs.cloudDownload, size: 16),
                  label: Text(appLocalizations.aiAppDownload),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AppIcon extends StatelessWidget {
  static final Map<String, Uint8List> _decodedCache = {};

  final String? localIcon;
  final String fallbackSvg;

  const _AppIcon({required this.localIcon, required this.fallbackSvg});

  static Uint8List? _decodeDataUri(String? uri) {
    if (uri == null || uri.isEmpty) {
      return null;
    }
    final cached = _decodedCache[uri];
    if (cached != null) {
      return cached;
    }
    final comma = uri.indexOf(',');
    if (comma < 0) {
      return null;
    }
    try {
      final bytes = base64Decode(uri.substring(comma + 1));
      if (_decodedCache.length > 64) {
        _decodedCache.clear();
      }
      _decodedCache[uri] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localBytes = _decodeDataUri(localIcon);
    if (localBytes != null) {
      return ClipRSuperellipse(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(
          localBytes,
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
      );
    }
    final svgBytes = _decodeDataUri(fallbackSvg);
    if (svgBytes != null) {
      return ClipRSuperellipse(
        borderRadius: BorderRadius.circular(12),
        child: SvgPicture.memory(
          svgBytes,
          width: 44,
          height: 44,
          fit: BoxFit.cover,
        ),
      );
    }
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: context.colorScheme.primaryContainer,
        shape: AppShape.lg,
      ),
      child: const SizedBox(
        width: 44,
        height: 44,
        child: Center(child: GlyphIcon(AppGlyphs.sparkle, size: 22)),
      ),
    );
  }
}
