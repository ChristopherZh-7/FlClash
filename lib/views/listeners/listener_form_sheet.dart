import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'proxy_picker_sheet.dart';

class ListenerFormSheet extends ConsumerStatefulWidget {
  final CustomListener? initial;

  const ListenerFormSheet({super.key, this.initial});

  @override
  ConsumerState<ListenerFormSheet> createState() => _ListenerFormSheetState();
}

class _ListenerFormSheetState extends ConsumerState<ListenerFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _portController;
  late final TextEditingController _ruleValueController;
  late final ScrollController _scrollController;
  late ProxyListenerType _type;
  late bool _allowLan;
  late ListenerTargetMode _targetMode;
  String? _targetProxy;
  late bool _bypassCn;
  late List<ListenerPortRule> _rules;
  ListenerRuleMatch _newRuleMatch = ListenerRuleMatch.domainSuffix;
  ListenerRuleAction _newRuleAction = ListenerRuleAction.direct;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scrollController = sheetScrollController(context);
    final initial = widget.initial;
    final defaultPort = initial?.port ?? _suggestNextPort();
    _nameController = TextEditingController(text: initial?.name ?? '');
    _portController = TextEditingController(text: defaultPort.toString());
    _ruleValueController = TextEditingController();
    _type = initial?.type ?? ProxyListenerType.mixed;
    _allowLan = initial?.allowLan ?? false;
    _targetMode = initial?.targetMode ?? ListenerTargetMode.proxy;
    _targetProxy =
        initial?.targetProxy ??
        ref.read(procRouteActionProvider.notifier).resolveDefaultProxyTarget();
    _bypassCn = initial?.bypassCn ?? true;
    _rules = [...?initial?.rules];
  }

  int _suggestNextPort() {
    final patch = ref.read(patchClashConfigProvider);
    final used = <int>{
      patch.mixedPort,
      patch.port,
      patch.socksPort,
      patch.redirPort,
      patch.tproxyPort,
      for (final item in ref.read(customListenersProvider)) item.port,
    };
    var port = 7881;
    while (used.contains(port) && port < 65000) {
      port++;
    }
    return port;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _portController.dispose();
    _ruleValueController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickProxy() async {
    final chosen = await showProxyPickerDialog(
      context,
      title: context.appLocalizations.listenerSelectProxy,
      selectedProxy: _targetProxy,
    );
    if (chosen != null && chosen.isNotEmpty && mounted) {
      setState(() {
        _targetProxy = chosen;
        _error = null;
      });
    }
  }

  void _addPortRule() {
    final value = _ruleValueController.text.trim();
    if (value.isEmpty) {
      return;
    }
    setState(() {
      _rules = [
        ..._rules,
        ListenerPortRule(
          match: _newRuleMatch,
          value: value,
          action: _newRuleAction,
        ),
      ];
      _ruleValueController.clear();
    });
  }

  void _save() {
    final port = int.tryParse(_portController.text.trim()) ?? 0;
    final candidate = CustomListener(
      id: widget.initial?.id ?? snowflake.id.toString(),
      name: _nameController.text.trim(),
      enabled: widget.initial?.enabled ?? true,
      type: _type,
      port: port,
      allowLan: _allowLan,
      targetMode: _targetMode,
      targetProxy: _targetMode == ListenerTargetMode.followRules
          ? null
          : _targetProxy,
      bypassCn: _bypassCn,
      rules: _rules,
    );
    final patch = ref.read(patchClashConfigProvider);
    final isDefault = isDefaultListenerId(candidate.id);
    final err = validateCustomListener(
      candidate,
      existing: ref.read(customListenersProvider),
      corePorts: {
        if (!isDefault) patch.mixedPort,
        patch.port,
        patch.socksPort,
        patch.redirPort,
        patch.tproxyPort,
      }..remove(0),
    );
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    ref.read(procRouteActionProvider.notifier).saveListener(candidate);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final isEditing = widget.initial != null;

    return Scaffold(
      title: isEditing
          ? appLocalizations.listenerEdit
          : appLocalizations.listenerAdd,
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
                    appLocalizations.name,
                    style: AppTextStyle.subheadline.of(
                      context,
                      emphasized: true,
                    ),
                  ),
                  TextField(
                    controller: _nameController,
                    autocorrect: false,
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                    decoration: InputDecoration(
                      hintText: appLocalizations.listenerAdd,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(
                    appLocalizations.port,
                    style: AppTextStyle.subheadline.of(
                      context,
                      emphasized: true,
                    ),
                  ),
                  TextField(
                    controller: _portController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                    decoration: const InputDecoration(hintText: '7881'),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    appLocalizations.listenerProtocol,
                    style: AppTextStyle.subheadline.of(
                      context,
                      emphasized: true,
                    ),
                  ),
                  SegmentedControl<ProxyListenerType>(
                    value: _type,
                    segments: const [
                      (ProxyListenerType.mixed, 'Mixed'),
                      (ProxyListenerType.http, 'HTTP'),
                      (ProxyListenerType.socks, 'SOCKS5'),
                    ],
                    onChanged: (value) => setState(() => _type = value),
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
                    Text(
                      appLocalizations.listenerAllowLan,
                      style: AppTextStyle.body.of(context),
                    ),
                    Switch(
                      value: _allowLan,
                      onChanged: (value) => setState(() => _allowLan = value),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    appLocalizations.listenerTargetMode,
                    style: AppTextStyle.subheadline.of(
                      context,
                      emphasized: true,
                    ),
                  ),
                  SegmentedControl<ListenerTargetMode>(
                    value: _targetMode,
                    segments: [
                      (
                        ListenerTargetMode.proxy,
                        appLocalizations.listenerFixedProxy,
                      ),
                      (
                        ListenerTargetMode.proxyWithBypass,
                        appLocalizations.listenerRuleSplit,
                      ),
                      (
                        ListenerTargetMode.followRules,
                        appLocalizations.listenerFollowRules,
                      ),
                    ],
                    onChanged: (value) => setState(() {
                      _targetMode = value;
                      _error = null;
                    }),
                  ),
                ],
              ),
              if (_targetMode != ListenerTargetMode.followRules) ...[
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(
                              appLocalizations.listenerCurrentProxy,
                              style: AppTextStyle.caption1
                                  .of(context)
                                  .copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                            ),
                            Text(
                              _targetProxy?.isNotEmpty == true
                                  ? _targetProxy!
                                  : appLocalizations.listenerSelectProxy,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyle.body
                                  .of(context, emphasized: true)
                                  .copyWith(color: colorScheme.primary),
                            ),
                          ],
                        ),
                      ),
                      const GlyphIcon(AppGlyphs.chevronForward, size: 18),
                    ],
                  ),
                ),
                if (_targetMode == ListenerTargetMode.proxyWithBypass)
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
                            appLocalizations.listenerBypassCn,
                            style: AppTextStyle.body.of(context),
                          ),
                        ),
                        Switch(
                          value: _bypassCn,
                          onChanged: (value) =>
                              setState(() => _bypassCn = value),
                        ),
                      ],
                    ),
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Text(
                      appLocalizations.listenerCustomRules,
                      style: AppTextStyle.subheadline.of(
                        context,
                        emphasized: true,
                      ),
                    ),
                    SegmentedControl<ListenerRuleMatch>(
                      value: _newRuleMatch,
                      segments: const [
                        (ListenerRuleMatch.domainSuffix, 'DOMAIN-SUFFIX'),
                        (ListenerRuleMatch.domain, 'DOMAIN'),
                        (ListenerRuleMatch.ipCidr, 'IP-CIDR'),
                      ],
                      onChanged: (value) =>
                          setState(() => _newRuleMatch = value),
                    ),
                    SegmentedControl<ListenerRuleAction>(
                      value: _newRuleAction,
                      segments: [
                        (ListenerRuleAction.direct, appLocalizations.direct),
                        (ListenerRuleAction.proxy, appLocalizations.proxies),
                        (ListenerRuleAction.reject, 'REJECT'),
                      ],
                      onChanged: (value) =>
                          setState(() => _newRuleAction = value),
                    ),
                    Row(
                      spacing: 8,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _ruleValueController,
                            autocorrect: false,
                            onSubmitted: (_) => _addPortRule(),
                            decoration: const InputDecoration(
                              hintText: 'example.com / 10.0.0.0/8',
                            ),
                          ),
                        ),
                        FilledButton(
                          onPressed: _addPortRule,
                          child: Text(appLocalizations.listenerAddPortRule),
                        ),
                      ],
                    ),
                    if (_rules.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var i = 0; i < _rules.length; i++)
                            Chip(
                              label:
                                  '${_rules[i].match.clashType},${_rules[i].value},${_rules[i].action.name.toUpperCase()}',
                              onDeleted: () => setState(() {
                                _rules = [
                                  for (var j = 0; j < _rules.length; j++)
                                    if (j != i) _rules[j],
                                ];
                              }),
                            ),
                        ],
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
