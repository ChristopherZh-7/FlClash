import 'dart:async';
import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens [ProxyPickerSheet] as a wide, fixed-height Routa-style centered modal
/// dialog on desktop (or bottom sheet on mobile).
Future<String?> showProxyPickerDialog(
  BuildContext context, {
  required String title,
  String? selectedProxy,
  bool allowDefault = false,
  String? defaultLabel,
}) {
  return showCenteredDialog<String>(
    context,
    maxWidth: 960,
    maxHeight: 660,
    fixedHeight: true,
    wrapInNestedPages: false,
    builder: (_) => ProxyPickerSheet(
      title: title,
      selectedProxy: selectedProxy,
      allowDefault: allowDefault,
      defaultLabel: defaultLabel,
    ),
  );
}

class ProxyPickerSheet extends ConsumerStatefulWidget {
  final String title;
  final String? selectedProxy;
  final bool allowDefault;
  final String? defaultLabel;

  const ProxyPickerSheet({
    super.key,
    required this.title,
    this.selectedProxy,
    this.allowDefault = false,
    this.defaultLabel,
  });

  @override
  ConsumerState<ProxyPickerSheet> createState() => _ProxyPickerSheetState();
}

class _ProxyPickerSheetState extends ConsumerState<ProxyPickerSheet> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final Set<String> _expandedProfiles = {};
  final Set<String> _expandedSubSections = {};
  final Set<String> _testingKeys = {};
  bool _initializedExpansion = false;
  bool _testingAll = false;
  bool _sortByDelay = false;
  String? _selectedProfileFilter;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _sectionKey(ProfileOutboundSection section, int index) =>
      section.profile?.id.toString() ?? 'section_$index';

  void _ensureInitialExpansion(List<ProfileOutboundSection> sections) {
    if (_initializedExpansion || sections.isEmpty) {
      return;
    }
    _initializedExpansion = true;
    final selected = widget.selectedProxy;
    if (selected != null && selected.isNotEmpty) {
      for (var i = 0; i < sections.length; i++) {
        final section = sections[i];
        final contains =
            section.groups.any((g) => g.name == selected) ||
            section.proxies.any((p) => p.name == selected);
        if (contains) {
          _expandedProfiles.add(_sectionKey(section, i));
          return;
        }
      }
    }
    _expandedProfiles.add(_sectionKey(sections.first, 0));
  }

  List<Proxy> _collectTestableProxies(
    Iterable<ProfileOutboundSection> sections,
  ) {
    final seen = <String>{};
    final out = <Proxy>[];
    for (final section in sections) {
      for (final proxy in section.proxies) {
        if (seen.add(proxy.name)) {
          out.add(proxy);
        }
      }
      for (final group in section.groups) {
        for (final proxy in group.all) {
          if (seen.add(proxy.name)) {
            out.add(proxy);
          }
        }
      }
    }
    return out;
  }

  Future<void> _testProxies(String key, List<Proxy> proxies) async {
    if (_testingKeys.contains(key) || proxies.isEmpty) {
      return;
    }
    setState(() => _testingKeys.add(key));
    try {
      final testUrl = ref.read(realTestUrlProvider());
      await ref
          .read(proxiesActionProvider.notifier)
          .delayTest(proxies, testUrl);
    } finally {
      if (mounted) {
        setState(() => _testingKeys.remove(key));
      }
    }
  }

  Future<void> _testAll(List<ProfileOutboundSection> sections) async {
    if (_testingAll) {
      return;
    }
    final proxies = _collectTestableProxies(sections);
    if (proxies.isEmpty) {
      return;
    }
    setState(() => _testingAll = true);
    try {
      final testUrl = ref.read(realTestUrlProvider());
      await ref
          .read(proxiesActionProvider.notifier)
          .delayTest(proxies, testUrl);
    } finally {
      if (mounted) {
        setState(() => _testingAll = false);
      }
    }
  }

  int _delayScore(int? delay) {
    if (delay == null || delay <= 0) {
      return 1 << 30;
    }
    return delay;
  }

  int? _lookupDelay({
    required String proxyName,
    String? groupTestUrl,
    required String defaultTestUrl,
    required List<Group> groups,
    required Map<String, String> selectedMap,
    required DelayMap delayMap,
  }) {
    final primary = computeProxyDelayState(
      proxyName: proxyName,
      testUrl: defaultTestUrl,
      groups: groups,
      selectedMap: selectedMap,
      delayMap: delayMap,
    ).delay;
    if (primary != 0) {
      return primary;
    }
    if (groupTestUrl != null &&
        groupTestUrl.isNotEmpty &&
        groupTestUrl != defaultTestUrl) {
      return computeProxyDelayState(
        proxyName: proxyName,
        testUrl: groupTestUrl,
        groups: groups,
        selectedMap: selectedMap,
        delayMap: delayMap,
      ).delay;
    }
    return primary;
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final profiles = ref.watch(profilesProvider);
    final primaryProfileId = ref.watch(currentProfileIdProvider);
    final groups = ref.watch(groupsProvider);
    final selectedMap = ref.watch(selectedMapProvider);
    final delayMap = ref.watch(delayDataSourceProvider);
    final defaultTestUrl = ref.watch(realTestUrlProvider());

    final allSections = groupOutboundsByProfile(
      profiles: profiles,
      primaryProfileId: primaryProfileId,
      allGroups: groups,
    );
    _ensureInitialExpansion(allSections);

    if (_selectedProfileFilter != null &&
        !allSections.asMap().entries.any(
          (e) => _sectionKey(e.value, e.key) == _selectedProfileFilter,
        )) {
      _selectedProfileFilter = null;
    }

    final query = _query.trim().toLowerCase();
    final totalCandidates = allSections.fold<int>(
      0,
      (sum, section) => sum + section.groups.length + section.proxies.length,
    );

    final visibleBlocks = <_ProfileBlock>[];
    final testableSections = <ProfileOutboundSection>[];
    var shownCandidates = 0;

    for (var i = 0; i < allSections.length; i++) {
      final section = allSections[i];
      final key = _sectionKey(section, i);
      if (_selectedProfileFilter != null && _selectedProfileFilter != key) {
        continue;
      }
      final profileTitle = section.title.isNotEmpty
          ? section.title
          : appLocalizations.profile;
      final profileMatched =
          query.isNotEmpty && profileTitle.toLowerCase().contains(query);

      final groupEntries = <_PickerOption>[];
      for (final group in section.groups) {
        final displayName = section.displayNameOf(group.name);
        final currentRaw = group.getCurrentSelectedName(
          selectedMap[group.name] ?? '',
        );
        final currentDisplay = currentRaw.isNotEmpty
            ? section.displayNameOf(currentRaw)
            : '';
        final subtitle = currentDisplay.isNotEmpty
            ? '${group.type.value} · $currentDisplay'
            : group.type.value;
        if (query.isEmpty ||
            profileMatched ||
            displayName.toLowerCase().contains(query) ||
            group.name.toLowerCase().contains(query) ||
            subtitle.toLowerCase().contains(query)) {
          final delay = _lookupDelay(
            proxyName: group.name,
            groupTestUrl: group.testUrl,
            defaultTestUrl: defaultTestUrl,
            groups: groups,
            selectedMap: selectedMap,
            delayMap: delayMap,
          );
          groupEntries.add(
            _PickerOption(
              outboundName: group.name,
              displayName: displayName,
              subtitle: subtitle,
              protocol: group.type.value,
              source: profileTitle,
              delay: delay,
              isGroup: true,
              testProxies: group.all,
            ),
          );
        }
      }

      final nodeEntries = <_PickerOption>[];
      for (final proxy in section.proxies) {
        final displayName = section.displayNameOf(proxy.name);
        if (query.isEmpty ||
            profileMatched ||
            displayName.toLowerCase().contains(query) ||
            proxy.name.toLowerCase().contains(query) ||
            proxy.type.toLowerCase().contains(query)) {
          final delay = _lookupDelay(
            proxyName: proxy.name,
            defaultTestUrl: defaultTestUrl,
            groups: groups,
            selectedMap: selectedMap,
            delayMap: delayMap,
          );
          nodeEntries.add(
            _PickerOption(
              outboundName: proxy.name,
              displayName: displayName,
              subtitle: proxy.type,
              protocol: proxy.type,
              source: profileTitle,
              delay: delay,
              isGroup: false,
              testProxies: [proxy],
            ),
          );
        }
      }

      if (query.isNotEmpty &&
          !profileMatched &&
          groupEntries.isEmpty &&
          nodeEntries.isEmpty) {
        continue;
      }

      if (_sortByDelay) {
        groupEntries.sort(
          (a, b) => _delayScore(a.delay).compareTo(_delayScore(b.delay)),
        );
        nodeEntries.sort(
          (a, b) => _delayScore(a.delay).compareTo(_delayScore(b.delay)),
        );
      }

      shownCandidates += groupEntries.length + nodeEntries.length;
      testableSections.add(section);
      visibleBlocks.add(
        _ProfileBlock(
          key: key,
          section: section,
          title: profileTitle,
          groups: groupEntries,
          proxies: nodeEntries,
        ),
      );
    }

    final currentDisplayLabel = () {
      final raw = widget.selectedProxy?.trim() ?? '';
      if (raw.isEmpty) {
        return widget.allowDefault
            ? (widget.defaultLabel ?? appLocalizations.procTargetDefault)
            : (isZh ? '未选择' : 'None');
      }
      final parsed = parsePrefixedOutbound(
        raw,
        profiles: profiles,
        primaryProfileId: primaryProfileId,
      );
      if (profiles.length > 1 && parsed.profile != null) {
        return '${parsed.profile!.realLabel} · ${parsed.displayName}';
      }
      return parsed.displayName;
    }();

    final isSingleProfileView =
        _selectedProfileFilter != null || allSections.length <= 1;

    return ColoredBox(
      color: SurfaceLevel.page.colorOf(colorScheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Fixed modal header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 16, 12),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.title3.of(context, emphasized: true),
                  ),
                ),
                IconButton(
                  tooltip: appLocalizations.close,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const GlyphIcon(AppGlyphs.close, size: 18),
                ),
              ],
            ),
          ),

          // 2. Fixed search + actions + profile filter chips toolbar
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: SearchField(
                        controller: _searchController,
                        fill: colorScheme.surfaceContainerHigh,
                        hintText: isZh
                            ? '搜索节点、策略组、来源或协议'
                            : 'Search proxies, groups, or protocols',
                        onChanged: (value) => setState(() => _query = value),
                      ),
                    ),
                    if (_sortByDelay)
                      FilledButton(
                        onPressed: _testingAll
                            ? null
                            : () => setState(() => _sortByDelay = false),
                        child: Text(isZh ? '恢复默认排序' : 'Default Order'),
                      )
                    else
                      OutlinedButton(
                        onPressed: _testingAll
                            ? null
                            : () => setState(() => _sortByDelay = true),
                        child: Text(isZh ? '延迟排序' : 'Sort by Delay'),
                      ),
                    OutlinedButton(
                      onPressed: _testingAll || testableSections.isEmpty
                          ? null
                          : () => unawaited(_testAll(testableSections)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 6,
                        children: [
                          if (_testingAll)
                            const ActivityIndicator(size: 14)
                          else
                            const GlyphIcon(AppGlyphs.bolt, size: 15),
                          Text(
                            _testingAll
                                ? (isZh ? '测量中…' : 'Testing…')
                                : (isZh ? '测延迟' : appLocalizations.delayTest),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (allSections.length > 1)
                  Row(
                    spacing: 8,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        isZh ? '分组' : appLocalizations.profiles,
                        style: AppTextStyle.caption1
                            .of(context)
                            .copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            spacing: 6,
                            children: [
                              _FilterPill(
                                label: isZh ? '全部分组' : 'All',
                                selected: _selectedProfileFilter == null,
                                onTap: () => setState(
                                  () => _selectedProfileFilter = null,
                                ),
                              ),
                              for (var i = 0; i < allSections.length; i++)
                                _FilterPill(
                                  label: allSections[i].title.isNotEmpty
                                      ? allSections[i].title
                                      : appLocalizations.profile,
                                  selected:
                                      _selectedProfileFilter ==
                                      _sectionKey(allSections[i], i),
                                  onTap: () {
                                    final key = _sectionKey(allSections[i], i);
                                    setState(() {
                                      _selectedProfileFilter = key;
                                      _expandedProfiles.add(key);
                                    });
                                  },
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

          const Divider(height: 1),

          // 3. Fixed-height scrollable body (never jumps across filter/collapse states)
          Expanded(
            child: visibleBlocks.isEmpty && !widget.allowDefault
                ? Center(
                    child: Text(
                      query.isNotEmpty
                          ? (isZh ? '未找到匹配节点' : 'No matching proxies')
                          : appLocalizations.nullTip(appLocalizations.proxies),
                      style: AppTextStyle.body
                          .of(context)
                          .copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  )
                : SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [
                        if (widget.allowDefault)
                          _DefaultOptionBanner(
                            title:
                                widget.defaultLabel ??
                                appLocalizations.procTargetDefault,
                            subtitle: appLocalizations.listenerFollowRules,
                            selected:
                                widget.selectedProxy == null ||
                                widget.selectedProxy!.isEmpty,
                            onTap: () => Navigator.of(context).pop(''),
                          ),
                        for (final block in visibleBlocks)
                          _buildProfileBlock(
                            context,
                            block: block,
                            isSingleProfileView: isSingleProfileView,
                            queryActive: query.isNotEmpty,
                            isZh: isZh,
                          ),
                      ],
                    ),
                  ),
          ),

          const Divider(height: 1),

          // 4. Fixed footer
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
            child: Row(
              spacing: 16,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 2,
                    children: [
                      Text(
                        isZh
                            ? '正在使用：$currentDisplayLabel'
                            : 'Current: $currentDisplayLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.subheadline.of(
                          context,
                          emphasized: true,
                        ),
                      ),
                      Text(
                        isZh
                            ? '点击节点即切换 · $shownCandidates / $totalCandidates 个候选'
                            : 'Click to switch · $shownCandidates / $totalCandidates candidates',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.caption1
                            .of(context)
                            .copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(appLocalizations.close),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileBlock(
    BuildContext context, {
    required _ProfileBlock block,
    required bool isSingleProfileView,
    required bool queryActive,
    required bool isZh,
  }) {
    final appLocalizations = context.appLocalizations;
    final profileExpanded =
        isSingleProfileView ||
        queryActive ||
        _expandedProfiles.contains(block.key);
    final groupsKey = '${block.key}::groups';
    final proxiesKey = '${block.key}::proxies';
    final groupsExpanded =
        queryActive || _expandedSubSections.contains(groupsKey);
    final proxiesExpanded =
        queryActive || _expandedSubSections.contains(proxiesKey);

    final selectedGroup = block.groups
        .where((g) => g.outboundName == widget.selectedProxy)
        .firstOrNull;
    final selectedProxy = block.proxies
        .where((p) => p.outboundName == widget.selectedProxy)
        .firstOrNull;
    final profileHasSelection = selectedGroup != null || selectedProxy != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (!isSingleProfileView)
          _ProfileSectionHeader(
            title: block.title,
            groupCount: block.groups.length,
            proxyCount: block.proxies.length,
            expanded: profileExpanded,
            hasSelection: profileHasSelection,
            isTesting: _testingAll || _testingKeys.contains(block.key),
            onDelayTest: () => unawaited(
              _testProxies(block.key, _collectTestableProxies([block.section])),
            ),
            onToggle: () => setState(() {
              if (_expandedProfiles.contains(block.key)) {
                _expandedProfiles.remove(block.key);
              } else {
                _expandedProfiles.add(block.key);
              }
            }),
          ),
        if (profileExpanded) ...[
          if (block.groups.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(left: isSingleProfileView ? 0 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  _CollapsibleSubHeader(
                    glyph: AppGlyphs.nodeGroup,
                    label: appLocalizations.proxyGroup,
                    count: block.groups.length,
                    selectedPreview: selectedGroup?.displayName,
                    expanded: groupsExpanded,
                    isTesting: _testingAll || _testingKeys.contains(groupsKey),
                    onDelayTest: () => unawaited(
                      _testProxies(groupsKey, [
                        for (final g in block.groups) ...g.testProxies,
                      ]),
                    ),
                    onToggle: () => setState(() {
                      if (_expandedSubSections.contains(groupsKey)) {
                        _expandedSubSections.remove(groupsKey);
                      } else {
                        _expandedSubSections.add(groupsKey);
                      }
                    }),
                  ),
                  if (groupsExpanded)
                    _NodeCardGrid(
                      items: block.groups,
                      selectedOutbound: widget.selectedProxy,
                      showSource: !isSingleProfileView,
                      testingKeys: _testingKeys,
                      testingAll: _testingAll,
                      isZh: isZh,
                      onSelect: (outbound) =>
                          Navigator.of(context).pop(outbound),
                      onTestSingle: (item) => unawaited(
                        _testProxies(
                          'single:${item.outboundName}',
                          item.testProxies,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (block.proxies.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(left: isSingleProfileView ? 0 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  _CollapsibleSubHeader(
                    glyph: AppGlyphs.proxies,
                    label: appLocalizations.proxies,
                    count: block.proxies.length,
                    selectedPreview: selectedProxy?.displayName,
                    expanded: proxiesExpanded,
                    isTesting: _testingAll || _testingKeys.contains(proxiesKey),
                    onDelayTest: () => unawaited(
                      _testProxies(proxiesKey, [
                        for (final p in block.proxies) ...p.testProxies,
                      ]),
                    ),
                    onToggle: () => setState(() {
                      if (_expandedSubSections.contains(proxiesKey)) {
                        _expandedSubSections.remove(proxiesKey);
                      } else {
                        _expandedSubSections.add(proxiesKey);
                      }
                    }),
                  ),
                  if (proxiesExpanded)
                    _NodeCardGrid(
                      items: block.proxies,
                      selectedOutbound: widget.selectedProxy,
                      showSource: !isSingleProfileView,
                      testingKeys: _testingKeys,
                      testingAll: _testingAll,
                      isZh: isZh,
                      onSelect: (outbound) =>
                          Navigator.of(context).pop(outbound),
                      onTestSingle: (item) => unawaited(
                        _testProxies(
                          'single:${item.outboundName}',
                          item.testProxies,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _ProfileBlock {
  final String key;
  final ProfileOutboundSection section;
  final String title;
  final List<_PickerOption> groups;
  final List<_PickerOption> proxies;

  const _ProfileBlock({
    required this.key,
    required this.section,
    required this.title,
    required this.groups,
    required this.proxies,
  });
}

class _PickerOption {
  final String outboundName;
  final String displayName;
  final String subtitle;
  final String protocol;
  final String source;
  final int? delay;
  final bool isGroup;
  final List<Proxy> testProxies;

  const _PickerOption({
    required this.outboundName,
    required this.displayName,
    required this.subtitle,
    required this.protocol,
    required this.source,
    required this.delay,
    required this.isGroup,
    required this.testProxies,
  });
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return TonalChip(
      label: label,
      color: selected
          ? colorScheme.primary
          : colorScheme.surfaceContainerHighest,
      foregroundColor: selected
          ? colorScheme.onPrimary
          : colorScheme.onSurfaceVariant,
      onPressed: onTap,
    );
  }
}

class _DefaultOptionBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _DefaultOptionBanner({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Card(
      radius: AppCorner.lg,
      isSelected: selected,
      onPressed: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        spacing: 10,
        children: [
          GlyphIcon(
            AppGlyphs.nodeGroup,
            size: 18,
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  title,
                  style: AppTextStyle.body.of(context, emphasized: selected),
                ),
                Text(
                  subtitle,
                  style: AppTextStyle.caption1
                      .of(context)
                      .copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (selected)
            GlyphIcon(AppGlyphs.check, size: 18, color: colorScheme.primary),
        ],
      ),
    );
  }
}

class _ProfileSectionHeader extends StatelessWidget {
  final String title;
  final int groupCount;
  final int proxyCount;
  final bool expanded;
  final bool hasSelection;
  final bool isTesting;
  final VoidCallback onDelayTest;
  final VoidCallback onToggle;

  const _ProfileSectionHeader({
    required this.title,
    required this.groupCount,
    required this.proxyCount,
    required this.expanded,
    required this.hasSelection,
    required this.isTesting,
    required this.onDelayTest,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final countText =
        '${appLocalizations.proxyGroup} $groupCount · ${appLocalizations.proxies} $proxyCount';
    return Card(
      radius: AppCorner.xl,
      isSelected: hasSelection && !expanded,
      onPressed: onToggle,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        spacing: 10,
        children: [
          GlyphIcon(
            AppGlyphs.profiles,
            size: 18,
            color: hasSelection
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.headline.of(context, emphasized: true),
                ),
                Text(
                  countText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.caption1
                      .of(context)
                      .copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: appLocalizations.delayTest,
            onPressed: isTesting ? null : onDelayTest,
            icon: isTesting
                ? const ActivityIndicator(size: 16)
                : const GlyphIcon(AppGlyphs.bolt, size: 18),
          ),
          GlyphIcon(
            expanded ? AppGlyphs.chevronUp : AppGlyphs.chevronDown,
            size: 18,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class _CollapsibleSubHeader extends StatelessWidget {
  final Glyph glyph;
  final String label;
  final int count;
  final String? selectedPreview;
  final bool expanded;
  final bool isTesting;
  final VoidCallback onDelayTest;
  final VoidCallback onToggle;

  const _CollapsibleSubHeader({
    required this.glyph,
    required this.label,
    required this.count,
    required this.selectedPreview,
    required this.expanded,
    required this.isTesting,
    required this.onDelayTest,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final hasSelection = selectedPreview != null;
    return Card(
      radius: AppCorner.lg,
      isSelected: hasSelection && !expanded,
      onPressed: onToggle,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        spacing: 10,
        children: [
          GlyphIcon(
            glyph,
            size: 17,
            color: hasSelection
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          ),
          Text(
            label,
            style: AppTextStyle.subheadline.of(context, emphasized: true),
          ),
          TonalChip(
            label: '$count',
            color: hasSelection
                ? colorScheme.primaryContainer
                : colorScheme.surfaceContainerHighest,
            foregroundColor: hasSelection
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSurfaceVariant,
          ),
          Expanded(
            child: selectedPreview != null && !expanded
                ? Text(
                    selectedPreview!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.caption1
                        .of(context)
                        .copyWith(color: colorScheme.primary),
                  )
                : const SizedBox.shrink(),
          ),
          IconButton(
            tooltip: appLocalizations.delayTest,
            onPressed: isTesting ? null : onDelayTest,
            icon: isTesting
                ? const ActivityIndicator(size: 15)
                : const GlyphIcon(AppGlyphs.bolt, size: 16),
          ),
          GlyphIcon(
            expanded ? AppGlyphs.chevronUp : AppGlyphs.chevronDown,
            size: 18,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class _NodeCardGrid extends StatelessWidget {
  final List<_PickerOption> items;
  final String? selectedOutbound;
  final bool showSource;
  final Set<String> testingKeys;
  final bool testingAll;
  final bool isZh;
  final ValueChanged<String> onSelect;
  final ValueChanged<_PickerOption> onTestSingle;

  const _NodeCardGrid({
    required this.items,
    required this.selectedOutbound,
    required this.showSource,
    required this.testingKeys,
    required this.testingAll,
    required this.isZh,
    required this.onSelect,
    required this.onTestSingle,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        const minCardWidth = 212.0;
        final columns = math.max(
          1,
          ((constraints.maxWidth + gap) / (minCardWidth + gap)).floor(),
        );
        final cardWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final item in items)
              SizedBox(
                width: cardWidth,
                child: _NodeOptionCard(
                  item: item,
                  selected: selectedOutbound == item.outboundName,
                  showSource: showSource,
                  isTesting:
                      testingAll ||
                      testingKeys.contains('single:${item.outboundName}'),
                  isZh: isZh,
                  onTap: () => onSelect(item.outboundName),
                  onTest: () => onTestSingle(item),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NodeOptionCard extends StatelessWidget {
  final _PickerOption item;
  final bool selected;
  final bool showSource;
  final bool isTesting;
  final bool isZh;
  final VoidCallback onTap;
  final VoidCallback onTest;

  const _NodeOptionCard({
    required this.item,
    required this.selected,
    required this.showSource,
    required this.isTesting,
    required this.isZh,
    required this.onTap,
    required this.onTest,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final delay = item.delay;
    final delayText = switch (delay) {
      null || 0 => '',
      < 0 => isZh ? '超时' : 'Timeout',
      final ms => '$ms ms',
    };
    final delayColor = switch (delay) {
      null || 0 => colorScheme.onSurfaceVariant,
      < 0 => colorScheme.error,
      _ => colorScheme.delayColor(delay) ?? colorScheme.onSurfaceVariant,
    };
    final meta = item.isGroup
        ? item.subtitle
        : (showSource && item.source.isNotEmpty
              ? '${item.protocol} · ${item.source}'
              : item.protocol);

    return Card(
      radius: AppCorner.lg,
      isSelected: selected,
      onPressed: onTap,
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Row(
            spacing: 6,
            children: [
              Expanded(
                child: Text(
                  item.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.subheadline.of(context, emphasized: true),
                ),
              ),
              if (isTesting)
                const ActivityIndicator(size: 13)
              else if (delayText.isNotEmpty)
                Text(
                  delayText,
                  style: AppTextStyle.caption1
                      .of(context, emphasized: true)
                      .copyWith(color: delayColor),
                ),
            ],
          ),
          Row(
            spacing: 6,
            children: [
              Expanded(
                child: Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.caption1
                      .of(context)
                      .copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ),
              if (selected)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 3,
                  children: [
                    GlyphIcon(
                      AppGlyphs.checkCircle,
                      size: 13,
                      color: colorScheme.primary,
                    ),
                    Text(
                      isZh ? '当前' : 'Current',
                      style: AppTextStyle.caption2
                          .of(context, emphasized: true)
                          .copyWith(color: colorScheme.primary),
                    ),
                  ],
                ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: isTesting ? null : onTest,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: GlyphIcon(
                    AppGlyphs.bolt,
                    size: 14,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
