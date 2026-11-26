import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../listeners/proxy_picker_sheet.dart';

class ProcessRuleFormSheet extends ConsumerStatefulWidget {
  final ProcessRule? initial;

  const ProcessRuleFormSheet({super.key, this.initial});

  @override
  ConsumerState<ProcessRuleFormSheet> createState() =>
      _ProcessRuleFormSheetState();
}

class _ProcessRuleFormSheetState extends ConsumerState<ProcessRuleFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _patternController;
  late final ScrollController _scrollController;
  late List<ProcessEntry> _processes;
  ProcessMatchKind _entryKind = ProcessMatchKind.name;
  late ProcessTargetKind _targetKind;
  String? _targetValue;
  late ProcessFaultPolicy _onFault;
  late bool _resetOnChange;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scrollController = sheetScrollController(context);
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _patternController = TextEditingController();
    _processes = [...?initial?.processes];
    _targetKind = initial?.targetKind ?? ProcessTargetKind.defaultProxy;
    _targetValue = initial?.targetValue;
    _onFault = initial?.onFault ?? ProcessFaultPolicy.direct;
    _resetOnChange = initial?.resetOnChange ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _patternController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addEntry(ProcessEntry entry) {
    final normalized = ProcessEntry(
      pattern: normalizeProcessPattern(entry.pattern),
      kind: entry.kind,
    );
    final err = validateProcessEntry(normalized);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    final duplicate = _processes.any(
      (item) =>
          item.kind == normalized.kind &&
          item.pattern.toLowerCase() == normalized.pattern.toLowerCase(),
    );
    if (duplicate) {
      return;
    }
    setState(() {
      _processes = [..._processes, normalized];
      if (_nameController.text.trim().isEmpty) {
        final base = basenameOfWindowsPath(normalized.pattern);
        _nameController.text = base.replaceFirst(
          RegExp(r'\.exe$', caseSensitive: false),
          '',
        );
      }
      _error = null;
    });
  }

  void _addManual() {
    final raw = _patternController.text.trim();
    if (raw.isEmpty) {
      return;
    }
    final inferredKind = isProcessNamePattern(raw)
        ? ProcessMatchKind.name
        : ProcessMatchKind.path;
    final kind = _entryKind == ProcessMatchKind.path
        ? ProcessMatchKind.path
        : inferredKind;
    _addEntry(ProcessEntry(pattern: raw, kind: kind));
    if (_error == null) {
      _patternController.clear();
    }
  }

  Future<void> _pickRunningProcess() async {
    unawaited(
      ref.read(procRouteActionProvider.notifier).refreshRunningProcesses(),
    );
    final picked = await showNestedSheet<ProcessEntry>(
      context,
      builder: (_) => const _RunningProcessPickerSheet(),
    );
    if (picked != null && mounted) {
      _addEntry(picked);
    }
  }

  Future<void> _pickProxy() async {
    final chosen = await showProxyPickerDialog(
      context,
      title: context.appLocalizations.listenerSelectProxy,
      selectedProxy: _targetValue,
    );
    if (chosen != null && chosen.isNotEmpty && mounted) {
      setState(() {
        _targetValue = chosen;
        _error = null;
      });
    }
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Rule name cannot be empty');
      return;
    }
    if (_processes.isEmpty) {
      setState(() => _error = 'Add at least one process');
      return;
    }
    if (_targetKind == ProcessTargetKind.proxy &&
        (_targetValue == null || _targetValue!.isEmpty)) {
      setState(() => _error = 'Select a proxy or group');
      return;
    }
    if (_targetKind == ProcessTargetKind.listener &&
        (_targetValue == null || _targetValue!.isEmpty)) {
      setState(() => _error = 'Select a custom listener');
      return;
    }

    final rule = ProcessRule(
      id: widget.initial?.id ?? snowflake.id.toString(),
      name: name,
      enabled: widget.initial?.enabled ?? true,
      processes: _processes,
      targetKind: _targetKind,
      targetValue: switch (_targetKind) {
        ProcessTargetKind.listener || ProcessTargetKind.proxy => _targetValue,
        _ => null,
      },
      onFault: _onFault,
      resetOnChange: _resetOnChange,
      learnedPaths: widget.initial?.learnedPaths ?? const [],
      aiAppId: widget.initial?.aiAppId,
    );
    ref.read(procRouteActionProvider.notifier).saveProcessRule(rule);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final customListeners = extraCustomListeners(
      ref.watch(customListenersProvider),
    );
    final isEditing = widget.initial != null;

    return Scaffold(
      title: isEditing
          ? appLocalizations.procEditRule
          : appLocalizations.procAddRule,
      confirmationAction: IconButtonData(
        glyph: AppGlyphs.check,
        tooltip: appLocalizations.save,
        onPressed: _save,
      ),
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
              if (_error != null)
                DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colorScheme.errorContainer,
                    shape: AppShape.lg,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Text(
                      _error!,
                      style: AppTextStyle.footnote
                          .of(context)
                          .copyWith(color: colorScheme.onErrorContainer),
                    ),
                  ),
                ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(
                    appLocalizations.procRuleName,
                    style: AppTextStyle.subheadline.of(
                      context,
                      emphasized: true,
                    ),
                  ),
                  TextField(
                    controller: _nameController,
                    autocorrect: false,
                    decoration: InputDecoration(
                      hintText: appLocalizations.procRuleName,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        appLocalizations.procProcesses,
                        style: AppTextStyle.subheadline.of(
                          context,
                          emphasized: true,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => unawaited(_pickRunningProcess()),
                        icon: const GlyphIcon(AppGlyphs.appsList, size: 16),
                        label: Text(appLocalizations.procPickRunning),
                      ),
                    ],
                  ),
                  SegmentedControl<ProcessMatchKind>(
                    value: _entryKind,
                    segments: [
                      (ProcessMatchKind.name, appLocalizations.procMatchByName),
                      (ProcessMatchKind.path, appLocalizations.procMatchByPath),
                    ],
                    onChanged: (value) => setState(() => _entryKind = value),
                  ),
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _patternController,
                          autocorrect: false,
                          onSubmitted: (_) => _addManual(),
                          decoration: InputDecoration(
                            hintText: appLocalizations.procManualHint,
                          ),
                        ),
                      ),
                      FilledButton(
                        onPressed: _addManual,
                        child: Text(appLocalizations.add),
                      ),
                    ],
                  ),
                  if (_processes.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < _processes.length; i++)
                          Chip(
                            label:
                                '[${_processes[i].kind == ProcessMatchKind.path ? appLocalizations.procMatchByPath : appLocalizations.procMatchByName}] ${_processes[i].pattern}',
                            onDeleted: () => setState(() {
                              _processes = [
                                for (var j = 0; j < _processes.length; j++)
                                  if (j != i) _processes[j],
                              ];
                            }),
                          ),
                      ],
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    appLocalizations.procTarget,
                    style: AppTextStyle.subheadline.of(
                      context,
                      emphasized: true,
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in [
                        (
                          ProcessTargetKind.defaultProxy,
                          appLocalizations.procTargetDefault,
                        ),
                        (
                          ProcessTargetKind.proxy,
                          appLocalizations.procTargetProxy,
                        ),
                        if (customListeners.isNotEmpty)
                          (
                            ProcessTargetKind.listener,
                            appLocalizations.procTargetListener,
                          ),
                        (
                          ProcessTargetKind.direct,
                          appLocalizations.procTargetDirect,
                        ),
                        (
                          ProcessTargetKind.block,
                          appLocalizations.procTargetBlock,
                        ),
                      ])
                        Chip(
                          label: option.$2,
                          selected: _targetKind == option.$1,
                          onPressed: () => setState(() {
                            _targetKind = option.$1;
                            if (option.$1 == ProcessTargetKind.listener) {
                              _targetValue = customListeners.firstOrNull?.id;
                            } else if (option.$1 == ProcessTargetKind.proxy) {
                              _targetValue = ref
                                  .read(procRouteActionProvider.notifier)
                                  .resolveDefaultProxyTarget();
                            } else {
                              _targetValue = null;
                            }
                            _error = null;
                          }),
                        ),
                    ],
                  ),
                  if (_targetKind == ProcessTargetKind.proxy)
                    Card(
                      radius: AppCorner.lg,
                      onPressed: _pickProxy,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        spacing: 12,
                        children: [
                          const GlyphIcon(AppGlyphs.proxies, size: 18),
                          Expanded(
                            child: Text(
                              _targetValue?.isNotEmpty == true
                                  ? _targetValue!
                                  : appLocalizations.listenerSelectProxy,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyle.body
                                  .of(context, emphasized: true)
                                  .copyWith(color: colorScheme.primary),
                            ),
                          ),
                          const GlyphIcon(AppGlyphs.chevronForward, size: 18),
                        ],
                      ),
                    ),
                  if (_targetKind == ProcessTargetKind.listener)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final item in customListeners)
                          Chip(
                            label: '${item.name} (:${item.port})',
                            selected: _targetValue == item.id,
                            onPressed: () => setState(() {
                              _targetValue = item.id;
                              _error = null;
                            }),
                          ),
                      ],
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    appLocalizations.procFaultPolicy,
                    style: AppTextStyle.subheadline.of(
                      context,
                      emphasized: true,
                    ),
                  ),
                  SegmentedControl<ProcessFaultPolicy>(
                    value: _onFault,
                    segments: [
                      (
                        ProcessFaultPolicy.direct,
                        appLocalizations.procFaultDirect,
                      ),
                      (
                        ProcessFaultPolicy.block,
                        appLocalizations.procFaultBlock,
                      ),
                    ],
                    onChanged: (value) => setState(() => _onFault = value),
                  ),
                  if (_onFault == ProcessFaultPolicy.block)
                    DecoratedBox(
                      decoration: ShapeDecoration(
                        color: colorScheme.warningContainer,
                        shape: AppShape.lg,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Text(
                          appLocalizations.procFaultBlockHint,
                          style: AppTextStyle.caption1
                              .of(context)
                              .copyWith(color: colorScheme.onWarningContainer),
                        ),
                      ),
                    ),
                ],
              ),
              Card(
                radius: AppCorner.lg,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        appLocalizations.procResetOnChange,
                        style: AppTextStyle.body.of(context),
                      ),
                    ),
                    Switch(
                      value: _resetOnChange,
                      onChanged: (value) =>
                          setState(() => _resetOnChange = value),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RunningProcessPickerSheet extends ConsumerStatefulWidget {
  const _RunningProcessPickerSheet();

  @override
  ConsumerState<_RunningProcessPickerSheet> createState() =>
      _RunningProcessPickerSheetState();
}

class _RunningProcessPickerSheetState
    extends ConsumerState<_RunningProcessPickerSheet> {
  late final ScrollController _scrollController;
  String _query = '';
  ProcessMatchKind _matchKind = ProcessMatchKind.name;

  @override
  void initState() {
    super.initState();
    _scrollController = sheetScrollController(context);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final processes = ref.watch(runningProcessesProvider);
    final query = _query.trim().toLowerCase();
    final filtered = [
      for (final p in processes)
        if (query.isEmpty ||
            p.name.toLowerCase().contains(query) ||
            p.exePath.toLowerCase().contains(query))
          p,
    ];

    return Scaffold(
      title: appLocalizations.procPickRunning,
      searchState: AppBarSearchState(
        onSearch: (value) => setState(() => _query = value),
      ),
      iconActions: [
        IconButtonData(
          glyph: AppGlyphs.refresh,
          tooltip: appLocalizations.sync,
          onPressed: () => unawaited(
            ref
                .read(procRouteActionProvider.notifier)
                .refreshRunningProcesses(),
          ),
        ),
      ],
      body: Builder(
        builder: (context) => Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                context.contentTopPadding,
                16,
                10,
              ),
              child: SegmentedControl<ProcessMatchKind>(
                value: _matchKind,
                segments: [
                  (ProcessMatchKind.name, appLocalizations.procMatchByName),
                  (ProcessMatchKind.path, appLocalizations.procMatchByPath),
                ],
                onChanged: (value) => setState(() => _matchKind = value),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        appLocalizations.nullTip(
                          appLocalizations.procProcesses,
                        ),
                        style: AppTextStyle.body
                            .of(context)
                            .copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    )
                  : PrismListView(
                      controller: _scrollController,
                      itemCount: filtered.length,
                      padding: EdgeInsets.fromLTRB(
                        16,
                        4,
                        16,
                        20 + context.bottomInset,
                      ),
                      itemBuilder: (_, index) {
                        final item = filtered[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Card(
                            radius: AppCorner.lg,
                            onPressed: () => Navigator.of(context).pop(
                              ProcessEntry(
                                pattern: _matchKind == ProcessMatchKind.path
                                    ? item.exePath
                                    : item.name,
                                kind: _matchKind,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: SizedBox(
                              width: double.infinity,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 2,
                                children: [
                                  Text(
                                    item.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyle.body.of(
                                      context,
                                      emphasized: true,
                                    ),
                                  ),
                                  Text(
                                    item.exePath,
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
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
