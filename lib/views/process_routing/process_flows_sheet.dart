import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProcessFlowsSheet extends ConsumerStatefulWidget {
  const ProcessFlowsSheet({super.key});

  @override
  ConsumerState<ProcessFlowsSheet> createState() => _ProcessFlowsSheetState();
}

class _ProcessFlowsSheetState extends ConsumerState<ProcessFlowsSheet> {
  late final ScrollController _scrollController;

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
    final snapshot = ref.watch(procRouteSnapshotProvider);
    final rules = ref.watch(
      processRoutingSettingProvider.select((state) => state.rules),
    );
    final ruleNames = {for (final r in rules) r.id: r.name};
    final flows = snapshot.flows;

    return Scaffold(
      title: appLocalizations.procFlows,
      body: Builder(
        builder: (context) {
          if (flows.isEmpty) {
            return Center(
              child: NullStatus(
                illustration: NullStatusIllustration.connections,
                label: appLocalizations.procFlowsEmpty,
              ),
            );
          }
          return PrismListView(
            controller: _scrollController,
            itemCount: flows.length,
            padding: EdgeInsets.fromLTRB(
              16,
              context.contentTopPadding,
              16,
              24 + context.bottomInset,
            ),
            itemBuilder: (_, index) {
              final flow = flows[index];
              final procLabel = flow.exePath != null && flow.exePath!.isNotEmpty
                  ? basenameOfWindowsPath(flow.exePath!)
                  : 'PID ${flow.pid}';
              final matchedRule = flow.ruleId != null
                  ? ruleNames[flow.ruleId!]
                  : null;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  radius: AppCorner.lg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Row(
                        spacing: 8,
                        children: [
                          Expanded(
                            child: Text(
                              '$procLabel · ${flow.host}:${flow.port}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyle.subheadline.of(
                                context,
                                emphasized: true,
                              ),
                            ),
                          ),
                          TonalChip(
                            label: flow.udp ? 'UDP' : 'TCP',
                            color: colorScheme.surfaceContainerHighest,
                            foregroundColor: colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            matchedRule ?? 'PID ${flow.pid}',
                            style: AppTextStyle.caption1
                                .of(context)
                                .copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                          Text(
                            '↑ ${flow.sent.traffic.show}  ↓ ${flow.received.traffic.show}',
                            style: AppTextStyle.caption1
                                .of(context)
                                .copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
