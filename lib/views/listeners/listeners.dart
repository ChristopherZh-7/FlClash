import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'listener_form_sheet.dart';
import 'proxy_picker_sheet.dart';

class ListenersView extends ConsumerStatefulWidget {
  const ListenersView({super.key});

  @override
  ConsumerState<ListenersView> createState() => _ListenersViewState();
}

class _ListenersViewState extends ConsumerState<ListenersView> {
  late final ScrollController _scrollController;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _scrollController = sheetScrollController(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          ref.read(procRouteActionProvider.notifier).refreshListenerStats(),
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openForm([CustomListener? initial]) async {
    await showNestedSheet<bool>(
      context,
      builder: (_) => ListenerFormSheet(initial: initial),
    );
  }

  Future<void> _deleteListener(CustomListener item) async {
    final appLocalizations = context.appLocalizations;
    final confirmed = await dialogs.showMessage(
      title: appLocalizations.delete,
      message: TextSpan(
        text: appLocalizations.listenerDeleteConfirm(item.name),
      ),
      destructive: true,
    );
    if (confirmed == true) {
      ref.read(procRouteActionProvider.notifier).deleteListener(item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final customListeners = ref.watch(customListenersProvider);
    final (:mixedPort, :allowLan) = ref.watch(
      patchClashConfigProvider.select(
        (state) => (mixedPort: state.mixedPort, allowLan: state.allowLan),
      ),
    );
    final listeners = allEffectiveListeners(
      customListeners: customListeners,
      mixedPort: mixedPort,
      allowLan: allowLan,
      defaultName: appLocalizations.listenerDefaultName,
    );
    final stats = ref.watch(listenerStatsProvider);
    final isCoreRunning = ref.watch(isStartProvider);
    final systemProxy = ref.watch(
      networkSettingProvider.select((state) => state.systemProxy),
    );
    final systemProxyListenerId = ref.watch(systemProxyListenerIdProvider);

    final query = _query.trim().toLowerCase();
    final filtered = [
      for (final item in listeners)
        if (query.isEmpty ||
            item.name.toLowerCase().contains(query) ||
            item.port.toString().contains(query) ||
            (item.targetProxy?.toLowerCase().contains(query) ?? false))
          item,
    ];

    return Scaffold(
      title: appLocalizations.listeners,
      searchState: AppBarSearchState(
        onSearch: (value) => setState(() => _query = value),
      ),
      primaryAction: IconButtonData(
        glyph: AppGlyphs.add,
        tooltip: appLocalizations.listenerAdd,
        onPressed: () => unawaited(_openForm()),
      ),
      body: Builder(
        builder: (context) {
          if (filtered.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  24,
                  24,
                  24 + context.bottomInset,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 16,
                  children: [
                    NullStatus(
                      illustration: NullStatusIllustration.connections,
                      label: appLocalizations.listenerEmpty,
                    ),
                    FilledButton.icon(
                      onPressed: () => unawaited(_openForm()),
                      icon: const GlyphIcon(AppGlyphs.add, fill: 1, size: 18),
                      label: Text(appLocalizations.listenerAdd),
                    ),
                  ],
                ),
              ),
            );
          }
          return PrismListView(
            controller: _scrollController,
            itemCount: filtered.length,
            padding: EdgeInsets.fromLTRB(
              16,
              context.contentTopPadding,
              16,
              24 + context.bottomInset,
            ),
            itemBuilder: (_, index) {
              final item = filtered[index];
              final isDefault = isDefaultListenerId(item.id);
              final stat = stats[customListenerInboundName(item.id)];
              final isRunning =
                  isCoreRunning &&
                  item.enabled &&
                  (stat == null || stat.running);
              final isBindFailed =
                  isCoreRunning &&
                  item.enabled &&
                  stat != null &&
                  !stat.running;
              final isSystemProxy =
                  systemProxy &&
                  item.enabled &&
                  item.type == ProxyListenerType.mixed &&
                  (isDefault
                      ? (systemProxyListenerId == null ||
                            systemProxyListenerId == defaultListenerId)
                      : systemProxyListenerId == item.id);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ListenerCard(
                  listener: item,
                  isDefault: isDefault,
                  stat: stat,
                  isRunning: isRunning,
                  isBindFailed: isBindFailed,
                  isSystemProxy: isSystemProxy,
                  onEdit: () => unawaited(_openForm(item)),
                  onDelete: isDefault
                      ? null
                      : () => unawaited(_deleteListener(item)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ListenerCard extends ConsumerWidget {
  final CustomListener listener;
  final bool isDefault;
  final ListenerStat? stat;
  final bool isRunning;
  final bool isBindFailed;
  final bool isSystemProxy;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  const _ListenerCard({
    required this.listener,
    required this.isDefault,
    required this.stat,
    required this.isRunning,
    this.isBindFailed = false,
    required this.isSystemProxy,
    required this.onEdit,
    this.onDelete,
  });

  String _protocolLabel(ProxyListenerType type) => switch (type) {
    ProxyListenerType.mixed => 'Mixed',
    ProxyListenerType.http => 'HTTP',
    ProxyListenerType.socks => 'SOCKS5',
  };

  Future<void> _pickProxy(BuildContext context, WidgetRef ref) async {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final chosen = await showProxyPickerDialog(
      context,
      title: isZh
          ? '切换节点 · ${listener.name}'
          : '${context.appLocalizations.listenerSelectProxy} · ${listener.name}',
      selectedProxy: listener.targetProxy,
    );
    if (chosen != null && chosen.isNotEmpty) {
      final mode = listener.targetMode == ListenerTargetMode.followRules
          ? ListenerTargetMode.proxy
          : listener.targetMode;
      ref
          .read(procRouteActionProvider.notifier)
          .updateListenerProxy(listener.id, mode: mode, targetProxy: chosen);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final action = ref.read(procRouteActionProvider.notifier);
    final groups = ref.watch(groupsProvider);
    final profiles = ref.watch(profilesProvider);
    final primaryProfileId = ref.watch(currentProfileIdProvider);
    final selectedMap = ref.watch(selectedMapProvider);

    String formatOutboundLabel(String raw) {
      final parsed = parsePrefixedOutbound(
        raw,
        profiles: profiles,
        primaryProfileId: primaryProfileId,
      );
      if (profiles.length > 1 &&
          parsed.profile != null &&
          parsed.profile!.id !=
              (primaryProfileId ?? profiles.firstOrNull?.id)) {
        return '${parsed.profile!.realLabel} · ${parsed.displayName}';
      }
      return parsed.displayName;
    }

    final effectiveProxyName =
        listener.targetMode == ListenerTargetMode.followRules
        ? (action.resolveDefaultProxyTarget() ?? '')
        : (listener.targetProxy ?? '');
    final resolvedState = effectiveProxyName.isNotEmpty
        ? computeRealSelectedProxyState(
            effectiveProxyName,
            groups: groups,
            selectedMap: selectedMap,
          )
        : null;
    final delay = effectiveProxyName.isNotEmpty
        ? ref.watch(delayProvider(proxyName: effectiveProxyName))
        : null;
    final testKey = 'listener:${listener.id}';
    final isTesting = ref.watch(
      procRouteTestingKeysProvider.select((keys) => keys.contains(testKey)),
    );

    final listenHost = listener.allowLan ? '0.0.0.0' : '127.0.0.1';
    final addressText =
        '$listenHost:${listener.port} · ${_protocolLabel(listener.type)}';
    final upSpeed = '${(stat?.up ?? 0).traffic.show}/s';
    final downSpeed = '${(stat?.down ?? 0).traffic.show}/s';
    final totalTraffic =
        ((stat?.totalUp ?? 0) + (stat?.totalDown ?? 0)).traffic.show;

    return Card(
      radius: AppCorner.xl,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      listener.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.title3.of(context, emphasized: true),
                    ),
                    Text(
                      addressText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.footnote
                          .of(context)
                          .copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (isBindFailed)
                Tooltip(
                  message: Localizations.localeOf(context).languageCode == 'zh'
                      ? '端口 ${listener.port} 监听失败（可能已被其他程序占用）'
                      : 'Port ${listener.port} failed to listen (may already be in use)',
                  child: TonalChip(
                    label: Localizations.localeOf(context).languageCode == 'zh'
                        ? '端口占用'
                        : 'Port busy',
                    color: colorScheme.warningContainer,
                    foregroundColor: colorScheme.onWarningContainer,
                  ),
                )
              else
                TonalChip(
                  label: isRunning
                      ? appLocalizations.listenerRunning
                      : appLocalizations.listenerStopped,
                  color: isRunning
                      ? colorScheme.successContainer
                      : colorScheme.surfaceContainerHighest,
                  foregroundColor: isRunning
                      ? colorScheme.onSuccessContainer
                      : colorScheme.onSurfaceVariant,
                ),
              Switch(
                value: listener.enabled,
                onChanged: (value) =>
                    action.toggleListenerEnabled(listener.id, value),
              ),
              Visibility.maintain(
                visible: listener.type == ProxyListenerType.mixed,
                child: ExcludeSemantics(
                  excluding: listener.type != ProxyListenerType.mixed,
                  child: IgnorePointer(
                    ignoring: listener.type != ProxyListenerType.mixed,
                    child: isSystemProxy
                        ? FilledButton(
                            onPressed: listener.enabled
                                ? () => action.toggleSystemProxyForListener(
                                    listener.id,
                                  )
                                : null,
                            child: Text(appLocalizations.listenerSystemProxy),
                          )
                        : OutlinedButton(
                            onPressed: listener.enabled
                                ? () => action.toggleSystemProxyForListener(
                                    listener.id,
                                  )
                                : null,
                            child: Text(appLocalizations.listenerSystemProxy),
                          ),
                  ),
                ),
              ),
              IconButton(
                tooltip: appLocalizations.edit,
                icon: const GlyphIcon(AppGlyphs.sliders, size: 18),
                onPressed: onEdit,
              ),
              if (onDelete != null)
                IconButton(
                  tooltip: appLocalizations.delete,
                  icon: GlyphIcon(
                    AppGlyphs.delete,
                    size: 18,
                    color: colorScheme.error,
                  ),
                  onPressed: onDelete,
                )
              else
                const Visibility.maintain(
                  visible: false,
                  child: ExcludeSemantics(
                    child: IgnorePointer(
                      child: IconButton(
                        onPressed: null,
                        icon: SizedBox.square(dimension: 18),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const Divider(height: 1),
          Wrap(
            spacing: 24,
            runSpacing: 14,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 272, maxWidth: 272),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          appLocalizations.listenerCurrentProxy,
                          style: AppTextStyle.caption1
                              .of(context)
                              .copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                        TonalChip(
                          label: appLocalizations.listenerFollowRules,
                          color:
                              listener.targetMode ==
                                  ListenerTargetMode.followRules
                              ? colorScheme.primaryContainer
                              : colorScheme.surfaceContainerHighest,
                          foregroundColor:
                              listener.targetMode ==
                                  ListenerTargetMode.followRules
                              ? colorScheme.onPrimaryContainer
                              : colorScheme.onSurfaceVariant,
                          onPressed: () => action.updateListenerProxy(
                            listener.id,
                            mode: ListenerTargetMode.followRules,
                          ),
                        ),
                        TonalChip(
                          label: appLocalizations.listenerFixedProxy,
                          color: listener.targetMode == ListenerTargetMode.proxy
                              ? colorScheme.primaryContainer
                              : colorScheme.surfaceContainerHighest,
                          foregroundColor:
                              listener.targetMode == ListenerTargetMode.proxy
                              ? colorScheme.onPrimaryContainer
                              : colorScheme.onSurfaceVariant,
                          onPressed: () => action.updateListenerProxy(
                            listener.id,
                            mode: ListenerTargetMode.proxy,
                            targetProxy:
                                listener.targetProxy ??
                                action.resolveDefaultProxyTarget(),
                          ),
                        ),
                        TonalChip(
                          label: appLocalizations.listenerRuleSplit,
                          color:
                              listener.targetMode ==
                                  ListenerTargetMode.proxyWithBypass
                              ? colorScheme.primaryContainer
                              : colorScheme.surfaceContainerHighest,
                          foregroundColor:
                              listener.targetMode ==
                                  ListenerTargetMode.proxyWithBypass
                              ? colorScheme.onPrimaryContainer
                              : colorScheme.onSurfaceVariant,
                          onPressed: () => action.updateListenerProxy(
                            listener.id,
                            mode: ListenerTargetMode.proxyWithBypass,
                            targetProxy:
                                listener.targetProxy ??
                                action.resolveDefaultProxyTarget(),
                          ),
                        ),
                      ],
                    ),
                    PressSurface(
                      shape: AppShape.md,
                      fill: const Color(0x00000000),
                      onPressed: () => unawaited(_pickProxy(context, ref)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 6,
                          children: [
                            Flexible(
                              child: Text(
                                listener.targetMode ==
                                        ListenerTargetMode.followRules
                                    ? appLocalizations.listenerFollowRules
                                    : (listener.targetProxy?.isNotEmpty == true
                                          ? formatOutboundLabel(
                                              listener.targetProxy!,
                                            )
                                          : appLocalizations
                                                .listenerSelectProxy),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyle.headline
                                    .of(context, emphasized: true)
                                    .copyWith(color: colorScheme.primary),
                              ),
                            ),
                            GlyphIcon(
                              AppGlyphs.chevronDown,
                              size: 16,
                              color: colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (resolvedState != null &&
                        resolvedState.proxyName.isNotEmpty &&
                        resolvedState.proxyName != listener.targetProxy)
                      Text(
                        formatOutboundLabel(resolvedState.proxyName),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.caption1
                            .of(context)
                            .copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              _MetricBlock(
                label: appLocalizations.listenerProxyDelay,
                minWidth: 128,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Text(
                      switch (delay) {
                        null || 0 => '--',
                        < 0 => 'Timeout',
                        final ms => '$ms ms',
                      },
                      style: AppTextStyle.headline
                          .of(context, emphasized: true)
                          .copyWith(
                            color:
                                colorScheme.delayColor(delay) ??
                                colorScheme.onSurfaceVariant,
                          ),
                    ),
                    if (isTesting)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: ActivityIndicator(size: 16),
                      )
                    else
                      IconButton(
                        tooltip: appLocalizations.delayTest,
                        iconSize: 16,
                        padding: const EdgeInsets.all(2),
                        style: const ButtonStyle(
                          minimumSize: Size.square(24),
                          tapTargetSize: TapTargetSize.shrinkWrap,
                        ),
                        icon: const GlyphIcon(AppGlyphs.refresh, size: 15),
                        onPressed: effectiveProxyName.isEmpty
                            ? null
                            : () => unawaited(
                                action.testProxyDelay(
                                  proxyName: effectiveProxyName,
                                  trackingKey: testKey,
                                ),
                              ),
                      ),
                  ],
                ),
              ),
              _MetricBlock(
                label: appLocalizations.listenerUploadSpeed,
                child: Text(
                  upSpeed,
                  style: AppTextStyle.headline.of(context, emphasized: true),
                ),
              ),
              _MetricBlock(
                label: appLocalizations.listenerDownloadSpeed,
                child: Text(
                  downSpeed,
                  style: AppTextStyle.headline.of(context, emphasized: true),
                ),
              ),
              _MetricBlock(
                label: appLocalizations.listenerTotalTraffic,
                child: Text(
                  totalTraffic,
                  style: AppTextStyle.headline.of(context, emphasized: true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricBlock extends StatelessWidget {
  final String label;
  final Widget child;
  final double minWidth;

  const _MetricBlock({
    required this.label,
    required this.child,
    this.minWidth = 108,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            label,
            style: AppTextStyle.caption1
                .of(context)
                .copyWith(color: context.colorScheme.onSurfaceVariant),
          ),
          child,
        ],
      ),
    );
  }
}
