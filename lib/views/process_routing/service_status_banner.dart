import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProcServiceBanner extends ConsumerStatefulWidget {
  final bool showWhenHealthy;

  const ProcServiceBanner({super.key, this.showWhenHealthy = false});

  @override
  ConsumerState<ProcServiceBanner> createState() => _ProcServiceBannerState();
}

class _ProcServiceBannerState extends ConsumerState<ProcServiceBanner> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() task) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await task();
    } catch (error) {
      dialogs.showBanner(compactError(error), level: BannerLevel.error);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final snapshot = ref.watch(procRouteSnapshotProvider);
    final action = ref.read(procRouteActionProvider.notifier);

    if (!system.isWindows) {
      return DecoratedBox(
        decoration: ShapeDecoration(
          color: colorScheme.surfaceContainerHigh,
          shape: AppShape.xl,
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Text(
            appLocalizations.procWindowsOnly,
            style: AppTextStyle.footnote
                .of(context)
                .copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ),
      );
    }

    if (system.usesTunProcessRouting) {
      final coreRunning = ref.watch(isStartProvider);
      final tunEnabled = ref.watch(
        patchClashConfigProvider.select((state) => state.tun.enable),
      );
      final tunReady = coreRunning && tunEnabled;
      if (tunReady && !widget.showWhenHealthy) {
        return const SizedBox.shrink();
      }
      final bg = tunReady
          ? colorScheme.successContainer
          : colorScheme.warningContainer;
      final fg = tunReady
          ? colorScheme.onSuccessContainer
          : colorScheme.onWarningContainer;
      return DecoratedBox(
        decoration: ShapeDecoration(color: bg, shape: AppShape.xl),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                spacing: 10,
                children: [
                  GlyphIcon(
                    tunReady ? AppGlyphs.checkCircle : AppGlyphs.warning,
                    size: 18,
                    color: fg,
                  ),
                  Expanded(
                    child: Text(
                      tunReady
                          ? appLocalizations.procArm64TunRunning
                          : appLocalizations.procArm64TunRequired,
                      style: AppTextStyle.subheadline
                          .of(context, emphasized: true)
                          .copyWith(color: fg),
                    ),
                  ),
                  if (_busy)
                    const ActivityIndicator(size: 16)
                  else if (!tunReady)
                    FilledButton(
                      onPressed: () =>
                          unawaited(_run(action.enableTunForProcessRouting)),
                      child: Text(appLocalizations.procEnableTun),
                    ),
                ],
              ),
              if (!tunReady)
                Text(
                  appLocalizations.procArm64TunRequiredDesc,
                  style: AppTextStyle.caption1.of(context).copyWith(color: fg),
                ),
            ],
          ),
        ),
      );
    }

    if (system.isWindowsArm64 || snapshot.component == 'unsupportedArm64') {
      return DecoratedBox(
        decoration: ShapeDecoration(
          color: colorScheme.warningContainer,
          shape: AppShape.xl,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                spacing: 10,
                children: [
                  GlyphIcon(
                    AppGlyphs.warning,
                    size: 18,
                    color: colorScheme.onWarningContainer,
                  ),
                  Expanded(
                    child: Text(
                      appLocalizations.procArm64Unsupported,
                      style: AppTextStyle.subheadline
                          .of(context, emphasized: true)
                          .copyWith(color: colorScheme.onWarningContainer),
                    ),
                  ),
                  if (_busy)
                    const ActivityIndicator(size: 16)
                  else
                    OutlinedButton(
                      onPressed: () => unawaited(_run(action.uninstallService)),
                      child: Text(appLocalizations.procUninstallService),
                    ),
                ],
              ),
              Text(
                appLocalizations.procArm64UnsupportedDesc,
                style: AppTextStyle.caption1
                    .of(context)
                    .copyWith(color: colorScheme.onWarningContainer),
              ),
            ],
          ),
        ),
      );
    }

    final status = snapshot.status;
    final routingEnabled = ref.watch(
      processRoutingSettingProvider.select((state) => state.enabled),
    );
    final acknowledgedAt = ref.watch(procRouteAckInterruptionAtProvider);
    final rawInterruption = status?.lastInterruption;
    final activeInterruption =
        rawInterruption != null &&
            rawInterruption.atUnix > acknowledgedAt &&
            (routingEnabled ||
                rawInterruption.atUnix > procRouteSessionStartUnix)
        ? rawInterruption
        : null;
    final hasIssues =
        snapshot.applyErrors.isNotEmpty ||
        (status?.conflicts.isNotEmpty ?? false) ||
        activeInterruption != null;
    final healthy = snapshot.component == 'running' && !hasIssues;

    if (healthy && !widget.showWhenHealthy) {
      return const SizedBox.shrink();
    }

    final (bg, fg, title) = switch (snapshot.component) {
      'running' when !hasIssues => (
        colorScheme.successContainer,
        colorScheme.onSuccessContainer,
        appLocalizations.procServiceRunning,
      ),
      'running' => (
        colorScheme.warningContainer,
        colorScheme.onWarningContainer,
        appLocalizations.procServiceError,
      ),
      'notInstalled' => (
        colorScheme.warningContainer,
        colorScheme.onWarningContainer,
        appLocalizations.procServiceNotInstalled,
      ),
      'needsUpdate' => (
        colorScheme.warningContainer,
        colorScheme.onWarningContainer,
        appLocalizations.procServiceNeedsUpdate,
      ),
      'stopped' => (
        colorScheme.warningContainer,
        colorScheme.onWarningContainer,
        appLocalizations.procServiceStopped,
      ),
      'ownedByOtherUser' => (
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
        appLocalizations.procServiceOtherUser,
      ),
      _ => (
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
        snapshot.componentError ?? appLocalizations.procServiceError,
      ),
    };

    final details = <String>[
      if (snapshot.component != 'running' &&
          snapshot.componentError != null &&
          snapshot.componentError != title)
        snapshot.componentError!,
      ...snapshot.applyErrors,
      ...?status?.conflicts,
      if (activeInterruption case final interruption?) interruption.reason,
    ];

    return DecoratedBox(
      decoration: ShapeDecoration(color: bg, shape: AppShape.xl),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              spacing: 10,
              children: [
                GlyphIcon(
                  healthy ? AppGlyphs.checkCircle : AppGlyphs.warning,
                  size: 18,
                  color: fg,
                ),
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyle.subheadline
                        .of(context, emphasized: true)
                        .copyWith(color: fg),
                  ),
                ),
                if (_busy)
                  const ActivityIndicator(size: 16)
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (snapshot.component == 'notInstalled' ||
                          snapshot.component == 'needsUpdate')
                        FilledButton(
                          onPressed: () =>
                              unawaited(_run(action.installService)),
                          child: Text(
                            snapshot.component == 'needsUpdate'
                                ? appLocalizations.procUpdateService
                                : appLocalizations.procInstallService,
                          ),
                        ),
                      if (snapshot.component == 'stopped' ||
                          snapshot.component == 'error' ||
                          hasIssues)
                        OutlinedButton(
                          onPressed: () => unawaited(
                            _run(
                              () =>
                                  action.syncNow(retry: true, fetchFlows: true),
                            ),
                          ),
                          child: Text(appLocalizations.procRetrySync),
                        ),
                      if (widget.showWhenHealthy &&
                          snapshot.component == 'running') ...[
                        TextButton(
                          onPressed: () =>
                              unawaited(_run(action.cleanupFilters)),
                          child: Text(appLocalizations.procCleanupFilters),
                        ),
                        TextButton(
                          onPressed: () =>
                              unawaited(_run(action.uninstallService)),
                          child: Text(appLocalizations.procUninstallService),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
            if (details.isNotEmpty)
              for (final line in details.take(4))
                Text(
                  line,
                  style: AppTextStyle.caption1.of(context).copyWith(color: fg),
                ),
          ],
        ),
      ),
    );
  }
}
