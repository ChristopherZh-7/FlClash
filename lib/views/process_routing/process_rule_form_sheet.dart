import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../listeners/proxy_picker_sheet.dart';
import 'process_entry_badge.dart';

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
  bool _pickingProcess = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scrollController = sheetScrollController(context);
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _patternController = TextEditingController();
    _processes = [...?initial?.processes];
    if (_processes.isNotEmpty &&
        _processes.every((item) => item.kind == ProcessMatchKind.path)) {
      _entryKind = ProcessMatchKind.path;
    }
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

  String _localizedEntryError(ProcessEntry entry) {
    final appLocalizations = context.appLocalizations;
    if (entry.pattern.trim().isEmpty) {
      return appLocalizations.procErrEmptyPattern;
    }
    return entry.kind == ProcessMatchKind.path
        ? appLocalizations.procErrInvalidPath
        : appLocalizations.procErrInvalidName;
  }

  bool _addEntry(ProcessEntry entry) {
    final normalized = ProcessEntry(
      pattern: normalizeProcessPattern(entry.pattern),
      kind: entry.kind,
    );
    final err = validateProcessEntry(normalized);
    if (err != null) {
      setState(() => _error = _localizedEntryError(normalized));
      return false;
    }
    final duplicate = _processes.any(
      (item) =>
          item.kind == normalized.kind &&
          item.pattern.toLowerCase() == normalized.pattern.toLowerCase(),
    );
    if (duplicate) {
      setState(() => _error = context.appLocalizations.procErrDuplicate);
      return false;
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
    return true;
  }

  bool _addManual({bool warnIfEmpty = false}) {
    final cleaned = normalizeProcessPattern(_patternController.text);
    if (cleaned.isEmpty) {
      if (warnIfEmpty) {
        setState(() => _error = context.appLocalizations.procErrEmptyPattern);
      }
      return false;
    }
    var kind = _entryKind;
    if (kind == ProcessMatchKind.name && !isProcessNamePattern(cleaned)) {
      kind = ProcessMatchKind.path;
      setState(() => _entryKind = ProcessMatchKind.path);
    }
    final pattern = normalizeProcessInput(cleaned, kind);
    final added = _addEntry(ProcessEntry(pattern: pattern, kind: kind));
    if (added) {
      _patternController.clear();
    }
    return added;
  }

  Future<void> _browseExeFile() async {
    final appLocalizations = context.appLocalizations;
    final path = await picker.pickerExePath(
      dialogTitle: appLocalizations.procMatchByPath,
    );
    if (path == null || path.trim().isEmpty || !mounted) {
      return;
    }
    setState(() => _entryKind = ProcessMatchKind.path);
    _addEntry(ProcessEntry(pattern: path, kind: ProcessMatchKind.path));
  }

  Future<void> _pickRunningProcess() async {
    if (_pickingProcess) {
      return;
    }
    _pickingProcess = true;
    try {
      final picked = await showRunningProcessPickerDialog(
        context,
        initialKind: _entryKind,
      );
      if (picked != null && mounted) {
        setState(() => _entryKind = picked.kind);
        _addEntry(picked);
      }
    } finally {
      _pickingProcess = false;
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
    final appLocalizations = context.appLocalizations;
    if (_patternController.text.trim().isNotEmpty) {
      final committed = _addManual();
      if (!committed) {
        return;
      }
    }
    if (_processes.isEmpty) {
      setState(() => _error = appLocalizations.procErrNoProcesses);
      return;
    }
    var name = _nameController.text.trim();
    if (name.isEmpty) {
      final base = basenameOfWindowsPath(_processes.first.pattern);
      name = base.replaceFirst(RegExp(r'\.exe$', caseSensitive: false), '');
      _nameController.text = name;
    }
    if (name.isEmpty) {
      setState(() => _error = appLocalizations.procErrRuleNameEmpty);
      return;
    }
    if (_targetKind == ProcessTargetKind.proxy &&
        (_targetValue == null || _targetValue!.isEmpty)) {
      setState(() => _error = appLocalizations.procErrSelectProxy);
      return;
    }
    if (_targetKind == ProcessTargetKind.listener &&
        (_targetValue == null || _targetValue!.isEmpty)) {
      setState(() => _error = appLocalizations.procErrSelectListener);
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
      appTargetKind: widget.initial?.appTargetKind,
      appTargetValue: widget.initial?.appTargetValue,
      appInstallDir: widget.initial?.appInstallDir,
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
    final isPathMode = _entryKind == ProcessMatchKind.path;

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
                    onChanged: (value) => setState(() {
                      _entryKind = value;
                      _error = null;
                    }),
                  ),
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _patternController,
                          autocorrect: false,
                          onSubmitted: (_) => _addManual(warnIfEmpty: true),
                          decoration: InputDecoration(
                            hintText: isPathMode
                                ? appLocalizations.procManualHintPath
                                : appLocalizations.procManualHintName,
                          ),
                        ),
                      ),
                      if (isPathMode)
                        OutlinedButton.icon(
                          onPressed: () => unawaited(_browseExeFile()),
                          icon: const GlyphIcon(AppGlyphs.importFile, size: 16),
                          label: Text(appLocalizations.procBrowseExe),
                        ),
                      FilledButton(
                        onPressed: () => _addManual(warnIfEmpty: true),
                        child: Text(appLocalizations.add),
                      ),
                    ],
                  ),
                  if (_processes.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        appLocalizations.procSelectedCount(_processes.length),
                        style: AppTextStyle.caption1
                            .of(context, emphasized: true)
                            .copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [
                        for (var i = 0; i < _processes.length; i++)
                          ProcessEntryTile(
                            entry: _processes[i],
                            onDeleted: () => setState(() {
                              _processes = [
                                for (var j = 0; j < _processes.length; j++)
                                  if (j != i) _processes[j],
                              ];
                              _error = null;
                            }),
                          ),
                      ],
                    ),
                  ],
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
              if (!system.usesCoreProcessRouting)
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
                                .copyWith(
                                  color: colorScheme.onWarningContainer,
                                ),
                          ),
                        ),
                      ),
                  ],
                ),
              if (!system.usesCoreProcessRouting)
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

/// Opens the running process picker in an independent fixed-height centered
/// modal dialog (avoiding nested [PagedSheetRoute] snapshot transitions).
Future<ProcessEntry?> showRunningProcessPickerDialog(
  BuildContext context, {
  ProcessMatchKind initialKind = ProcessMatchKind.name,
}) {
  return showCenteredDialog<ProcessEntry>(
    context,
    maxWidth: 640,
    maxHeight: 620,
    fixedHeight: true,
    wrapInNestedPages: false,
    builder: (_) => _RunningProcessPickerSheet(initialKind: initialKind),
  );
}

class _RunningProcessPickerSheet extends ConsumerStatefulWidget {
  final ProcessMatchKind initialKind;

  const _RunningProcessPickerSheet({this.initialKind = ProcessMatchKind.name});

  @override
  ConsumerState<_RunningProcessPickerSheet> createState() =>
      _RunningProcessPickerSheetState();
}

class _RunningProcessPickerSheetState
    extends ConsumerState<_RunningProcessPickerSheet> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  String _query = '';
  late ProcessMatchKind _matchKind;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _matchKind = widget.initialKind;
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
    setState(() => _loading = true);
    try {
      await ref
          .read(procRouteActionProvider.notifier)
          .refreshRunningProcesses();
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _selectProcess(RunningProcess item) {
    if (_matchKind == ProcessMatchKind.path) {
      final path = normalizeProcessPattern(item.exePath);
      if (validateExePath(path) != null) {
        setState(() => _error = context.appLocalizations.procErrNoExePath);
        return;
      }
      Navigator.of(
        context,
      ).pop(ProcessEntry(pattern: path, kind: ProcessMatchKind.path));
      return;
    }
    Navigator.of(
      context,
    ).pop(ProcessEntry(pattern: item.name, kind: ProcessMatchKind.name));
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final processes = ref.watch(runningProcessesProvider);
    final query = _query.trim().toLowerCase();
    final filtered = [
      for (final p in processes)
        if (query.isEmpty ||
            p.name.toLowerCase().contains(query) ||
            p.exePath.toLowerCase().contains(query))
          p,
    ];
    final isPathMode = _matchKind == ProcessMatchKind.path;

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
                    appLocalizations.procPickRunning,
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

          // 2. Fixed search + match-mode toolbar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                SearchField(
                  controller: _searchController,
                  fill: colorScheme.surfaceContainerHigh,
                  hintText: isZh
                      ? '搜索进程名称或完整路径'
                      : 'Search process name or executable path',
                  onChanged: (value) => setState(() => _query = value),
                ),
                SegmentedControl<ProcessMatchKind>(
                  value: _matchKind,
                  segments: [
                    (ProcessMatchKind.name, appLocalizations.procMatchByName),
                    (ProcessMatchKind.path, appLocalizations.procMatchByPath),
                  ],
                  onChanged: (value) => setState(() {
                    _matchKind = value;
                    _error = null;
                  }),
                ),
                if (_error != null)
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
                        _error!,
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

          // 3. Fixed-height scrollable list body
          Expanded(
            child: _loading && processes.isEmpty
                ? const Center(child: ActivityIndicator.page())
                : filtered.isEmpty
                ? Center(
                    child: Text(
                      appLocalizations.nullTip(appLocalizations.procProcesses),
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
                      final hasValidPath =
                          validateExePath(item.exePath) == null;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          radius: AppCorner.lg,
                          onPressed: () => _selectProcess(item),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            spacing: 10,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 3,
                                  children: [
                                    Text(
                                      item.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyle.body
                                          .of(context, emphasized: !isPathMode)
                                          .copyWith(
                                            color: !isPathMode
                                                ? colorScheme.primary
                                                : colorScheme.onSurface,
                                          ),
                                    ),
                                    Text(
                                      item.exePath.isNotEmpty
                                          ? item.exePath
                                          : '—',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyle.caption1
                                          .of(
                                            context,
                                            emphasized:
                                                isPathMode && hasValidPath,
                                          )
                                          .copyWith(
                                            color: isPathMode
                                                ? (hasValidPath
                                                      ? colorScheme.tertiary
                                                      : colorScheme.error)
                                                : colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              ProcessMatchBadge(
                                kind: _matchKind,
                                compact: true,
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
                        ? '${filtered.length} / ${processes.length} 个运行中进程'
                        : '${filtered.length} / ${processes.length} running processes',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.caption1
                        .of(context)
                        .copyWith(color: colorScheme.onSurfaceVariant),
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
}
