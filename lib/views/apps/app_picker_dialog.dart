import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_icon_avatar.dart';

enum _AppPickerFilter { all, desktop, store, running, ai }

/// Opens the fixed-height ProxyRouter-style installed-app picker modal.
Future<void> showAppPickerDialog(
  BuildContext context, {
  VoidCallback? onOpenCustomRule,
}) {
  return showCenteredDialog<void>(
    context,
    maxWidth: 740,
    maxHeight: 640,
    fixedHeight: true,
    wrapInNestedPages: false,
    builder: (_) => AppPickerDialog(onOpenCustomRule: onOpenCustomRule),
  );
}

class AppPickerDialog extends ConsumerStatefulWidget {
  final VoidCallback? onOpenCustomRule;

  const AppPickerDialog({super.key, this.onOpenCustomRule});

  @override
  ConsumerState<AppPickerDialog> createState() => _AppPickerDialogState();
}

class _AppPickerDialogState extends ConsumerState<AppPickerDialog> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final Set<String> _requestedIconKeys = {};
  String _query = '';
  _AppPickerFilter _filter = _AppPickerFilter.all;
  bool _loading = false;
  bool _browsing = false;
  String? _statusMessage;

  Future<void> _warmIconsInBatches(List<AppIconRequest> requests) async {
    final action = ref.read(procRouteActionProvider.notifier);
    const batchSize = 20;
    for (var i = 0; i < requests.length; i += batchSize) {
      if (!mounted) {
        return;
      }
      final end = (i + batchSize < requests.length)
          ? i + batchSize
          : requests.length;
      await action.ensureIconsForTargets(requests.sublist(i, end));
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_refresh());
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_loading) {
      return;
    }
    setState(() {
      _loading = true;
      _statusMessage = null;
    });
    try {
      final action = ref.read(procRouteActionProvider.notifier);
      final apps = await action.refreshInstalledApps();
      unawaited(action.refreshAiAppsDetection());
      if (apps.isNotEmpty) {
        final iconCache = ref.read(appIconsProvider);
        final toWarm = <AppIconRequest>[];
        for (final app in apps) {
          final key = app.iconCacheKey;
          if (app.targetValue.isNotEmpty &&
              !iconCache.containsKey(key) &&
              _requestedIconKeys.add(key)) {
            toWarm.add((
              key: key,
              targetKind: app.targetKind,
              targetValue: app.targetValue,
            ));
          }
        }
        if (toWarm.isNotEmpty) {
          unawaited(_warmIconsInBatches(toWarm));
        }
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _browseCustomExe() async {
    if (_browsing) {
      return;
    }
    setState(() {
      _browsing = true;
      _statusMessage = null;
    });
    try {
      final path = await picker.pickerExePath(
        dialogTitle: context.appLocalizations.appsBrowseCustom,
      );
      if (path == null || path.trim().isEmpty || !mounted) {
        return;
      }
      final action = ref.read(procRouteActionProvider.notifier);
      final resolved = await action.resolveCustomApp(path);
      if (!mounted) {
        return;
      }
      if (resolved == null) {
        setState(
          () => _statusMessage = context.appLocalizations.procErrInvalidPath,
        );
        return;
      }
      action.addInstalledApp(resolved);
    } finally {
      if (mounted) {
        setState(() => _browsing = false);
      }
    }
  }

  bool _isAlreadyAdded(
    InstalledApp app,
    List<ProcessRule> rules, {
    String? aiAppId,
  }) {
    final appProcs = {for (final p in app.processes) p.toLowerCase()};
    for (final rule in rules) {
      if (aiAppId != null && rule.aiAppId == aiAppId) {
        return true;
      }
      if (rule.appTargetKind == app.targetKind &&
          rule.appTargetValue?.toLowerCase() == app.targetValue.toLowerCase()) {
        return true;
      }
      if (rule.processes.any(
        (p) =>
            p.kind == ProcessMatchKind.name &&
            appProcs.contains(p.pattern.toLowerCase()),
      )) {
        return true;
      }
    }
    return false;
  }

  String _sourceLabel(String source, bool isZh) {
    return switch (source) {
      'store' => isZh ? '商店' : 'Store',
      'running' => isZh ? '运行中' : 'Running',
      'registry' => isZh ? '桌面' : 'Desktop',
      _ => isZh ? '桌面' : 'Desktop',
    };
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final installedApps = ref.watch(installedAppsProvider);
    final iconCache = ref.watch(appIconsProvider);
    final rules = ref.watch(
      processRoutingSettingProvider.select((s) => s.rules),
    );
    final aiCatalog = ref.watch(aiAppsCatalogProvider).value ?? const [];
    final aiDetect = ref.watch(aiAppsDetectProvider);
    final action = ref.read(procRouteActionProvider.notifier);

    // Map known AI catalog process names -> catalog entry so AI apps can be
    // badged, filtered under "AI Tools", and carry fallback SVG icons.
    final aiByProc = <String, AiAppCatalogEntry>{};
    for (final entry in aiCatalog) {
      for (final proc in entry.processes) {
        aiByProc[proc.toLowerCase()] = entry;
      }
    }

    // Build unified candidate list (all discovered Windows apps + any detected
    // AI catalog app that wasn't already surfaced by the OS scanner).
    final candidates = <_PickerCandidate>[];
    final coveredAiIds = <String>{};
    for (final app in installedApps) {
      AiAppCatalogEntry? matchedAi;
      for (final p in app.processes) {
        matchedAi = aiByProc[p.toLowerCase()];
        if (matchedAi != null) {
          coveredAiIds.add(matchedAi.id);
          break;
        }
      }
      candidates.add(_PickerCandidate(app: app, aiEntry: matchedAi));
    }
    for (final ai in aiCatalog) {
      if (coveredAiIds.contains(ai.id)) {
        continue;
      }
      final detect = aiDetect[ai.id];
      if (detect?.installed == true &&
          detect?.targetKind != null &&
          detect?.targetValue != null) {
        candidates.add(
          _PickerCandidate(
            app: InstalledApp(
              id: 'ai:${ai.id}',
              name: ai.name,
              source: detect!.targetKind == 'aumid' ? 'store' : 'startMenu',
              targetKind: detect.targetKind!,
              targetValue: detect.targetValue!,
              processes: ai.processes,
              running: detect.running,
              localIcon: detect.localIcon,
            ),
            aiEntry: ai,
          ),
        );
      }
    }

    final query = _query.trim().toLowerCase();
    final filtered = <_PickerCandidate>[];
    for (final item in candidates) {
      final app = item.app;
      final matchesFilter = switch (_filter) {
        _AppPickerFilter.all => true,
        _AppPickerFilter.desktop =>
          app.source == 'startMenu' || app.source == 'registry',
        _AppPickerFilter.store => app.source == 'store',
        _AppPickerFilter.running => app.running,
        _AppPickerFilter.ai => item.aiEntry != null,
      };
      if (!matchesFilter) {
        continue;
      }
      if (query.isNotEmpty) {
        final nameHit = app.name.toLowerCase().contains(query);
        final procHit = app.processes.any(
          (p) => p.toLowerCase().contains(query),
        );
        final pathHit = app.targetValue.toLowerCase().contains(query);
        if (!nameHit && !procHit && !pathHit) {
          continue;
        }
      }
      filtered.add(item);
    }

    // Lazily warm native Windows icons for all filtered items in small batches
    // so scrolled/searched apps also display real icons without stalling frames.
    final missingIconTargets = <AppIconRequest>[];
    for (final item in filtered) {
      final key = item.app.iconCacheKey;
      if (!iconCache.containsKey(key) &&
          item.app.targetValue.isNotEmpty &&
          _requestedIconKeys.add(key)) {
        missingIconTargets.add((
          key: key,
          targetKind: item.app.targetKind,
          targetValue: item.app.targetValue,
        ));
      }
    }
    if (missingIconTargets.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_warmIconsInBatches(missingIconTargets));
        }
      });
    }

    return ColoredBox(
      color: SurfaceLevel.page.colorOf(colorScheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Fixed modal header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    appLocalizations.appsAdd,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.title3.of(context, emphasized: true),
                  ),
                ),
                IconButton(
                  tooltip: appLocalizations.sync,
                  onPressed: _loading ? null : () => unawaited(_refresh()),
                  icon: _loading
                      ? const ActivityIndicator(size: 16)
                      : const GlyphIcon(AppGlyphs.refresh, size: 18),
                ),
                IconButton(
                  tooltip: appLocalizations.close,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const GlyphIcon(AppGlyphs.close, size: 18),
                ),
              ],
            ),
          ),

          // 2. Fixed search + browse + filter bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: SearchField(
                        controller: _searchController,
                        fill: colorScheme.surfaceContainerHigh,
                        hintText: appLocalizations.appsSearchHint,
                        onChanged: (value) => setState(() => _query = value),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _browsing
                          ? null
                          : () => unawaited(_browseCustomExe()),
                      icon: _browsing
                          ? const ActivityIndicator(size: 14)
                          : const GlyphIcon(AppGlyphs.importFile, size: 16),
                      label: Text(appLocalizations.appsBrowseCustom),
                    ),
                  ],
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: 6,
                    children: [
                      for (final option in [
                        (_AppPickerFilter.all, appLocalizations.appsFilterAll),
                        (
                          _AppPickerFilter.desktop,
                          appLocalizations.appsFilterDesktop,
                        ),
                        (
                          _AppPickerFilter.store,
                          appLocalizations.appsFilterStore,
                        ),
                        (
                          _AppPickerFilter.running,
                          appLocalizations.appsFilterRunning,
                        ),
                        (_AppPickerFilter.ai, appLocalizations.appsFilterAi),
                      ])
                        Chip(
                          label: option.$2,
                          selected: _filter == option.$1,
                          onPressed: () => setState(() => _filter = option.$1),
                        ),
                    ],
                  ),
                ),
                if (_statusMessage != null)
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      color: colorScheme.errorContainer,
                      shape: AppShape.lg,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Text(
                        _statusMessage!,
                        style: AppTextStyle.caption1
                            .of(context)
                            .copyWith(color: colorScheme.onErrorContainer),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const Divider(height: 1),

          // 3. Fixed-height scrollable body
          Expanded(
            child: _loading && candidates.isEmpty
                ? const Center(child: ActivityIndicator.page())
                : filtered.isEmpty
                ? Center(
                    child: Text(
                      appLocalizations.nullTip(appLocalizations.appsHub),
                      style: AppTextStyle.body
                          .of(context)
                          .copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    itemCount: filtered.length,
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    itemBuilder: (_, index) {
                      final item = filtered[index];
                      final app = item.app;
                      final added = _isAlreadyAdded(
                        app,
                        rules,
                        aiAppId: item.aiEntry?.id,
                      );
                      final icon = iconCache[app.iconCacheKey] ?? app.localIcon;
                      final procSummary = app.processes.length <= 3
                          ? app.processes.join(' · ')
                          : '${app.processes.take(3).join(' · ')} +${app.processes.length - 3}';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          radius: AppCorner.lg,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            spacing: 12,
                            children: [
                              AppIconAvatar(
                                name: app.name,
                                localIcon: icon,
                                fallbackSvg: item.aiEntry?.icon,
                                size: 36,
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 3,
                                  children: [
                                    Row(
                                      spacing: 6,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            app.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyle.body.of(
                                              context,
                                              emphasized: true,
                                            ),
                                          ),
                                        ),
                                        if (app.running)
                                          DecoratedBox(
                                            decoration: ShapeDecoration(
                                              color: colorScheme.success,
                                              shape: AppShape.full,
                                            ),
                                            child: const SizedBox(
                                              width: 7,
                                              height: 7,
                                            ),
                                          ),
                                        TonalChip(
                                          label: _sourceLabel(app.source, isZh),
                                          color: colorScheme
                                              .surfaceContainerHighest,
                                          foregroundColor:
                                              colorScheme.onSurfaceVariant,
                                        ),
                                      ],
                                    ),
                                    Text(
                                      procSummary,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyle.caption1
                                          .of(context)
                                          .copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              if (added)
                                TonalChip(
                                  label: appLocalizations.appsAdded,
                                  color: colorScheme.successContainer,
                                  foregroundColor:
                                      colorScheme.onSuccessContainer,
                                )
                              else
                                FilledButton(
                                  onPressed: () {
                                    action.addInstalledApp(
                                      app,
                                      aiAppId: item.aiEntry?.id,
                                    );
                                  },
                                  child: Text(appLocalizations.add),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          const Divider(height: 1),

          // 4. Fixed footer
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text(
                    isZh
                        ? '${filtered.length} / ${candidates.length} 个应用'
                        : '${filtered.length} / ${candidates.length} apps',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.caption1
                        .of(context)
                        .copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ),
                if (widget.onOpenCustomRule != null)
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onOpenCustomRule!();
                    },
                    child: Text(appLocalizations.appsCustomRule),
                  ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(appLocalizations.confirm),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerCandidate {
  final InstalledApp app;
  final AiAppCatalogEntry? aiEntry;

  const _PickerCandidate({required this.app, this.aiEntry});
}
