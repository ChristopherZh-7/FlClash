import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

class ProcessMatchBadge extends StatelessWidget {
  final ProcessMatchKind kind;
  final bool compact;

  const ProcessMatchBadge({
    super.key,
    required this.kind,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final isPath = kind == ProcessMatchKind.path;
    final background = isPath
        ? colorScheme.tertiaryContainer
        : colorScheme.primaryContainer;
    final foreground = isPath
        ? colorScheme.onTertiaryContainer
        : colorScheme.onPrimaryContainer;
    final borderColor = (isPath ? colorScheme.tertiary : colorScheme.primary)
        .withValues(alpha: 0.45);
    final label = isPath
        ? appLocalizations.procMatchByPath
        : appLocalizations.procMatchByName;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: background,
        shape: AppShape.full.copyWith(
          side: BorderSide(color: borderColor, width: 1),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 8,
          vertical: compact ? 2 : 3,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            GlyphIcon(
              isPath ? AppGlyphs.importFile : AppGlyphs.appsList,
              size: compact ? 11 : 12,
              color: foreground,
            ),
            Text(
              label,
              style: AppTextStyle.caption1
                  .of(context, emphasized: true)
                  .copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}

class ProcessEntryTile extends StatelessWidget {
  final ProcessEntry entry;
  final VoidCallback onDeleted;

  const ProcessEntryTile({
    super.key,
    required this.entry,
    required this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final isPath = entry.kind == ProcessMatchKind.path;
    final title = isPath ? basenameOfWindowsPath(entry.pattern) : entry.pattern;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colorScheme.surfaceContainerLowest,
        shape: AppShape.lg.copyWith(
          side: BorderSide(color: colorScheme.outlineVariant, width: 1),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
        child: Row(
          spacing: 10,
          children: [
            ProcessMatchBadge(kind: entry.kind),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.body
                        .of(context, emphasized: true)
                        .copyWith(color: colorScheme.onSurface),
                  ),
                  if (isPath)
                    Text(
                      entry.pattern,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.caption1
                          .of(context)
                          .copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: appLocalizations.delete,
              icon: GlyphIcon(
                AppGlyphs.close,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
              onPressed: onDeleted,
            ),
          ],
        ),
      ),
    );
  }
}

class ProcessEntryTag extends StatelessWidget {
  final ProcessEntry entry;

  const ProcessEntryTag({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Tooltip(
      message: entry.pattern,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: colorScheme.surfaceContainerLow,
          shape: AppShape.md.copyWith(
            side: BorderSide(color: colorScheme.outlineVariant, width: 1),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 4, 10, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              ProcessMatchBadge(kind: entry.kind, compact: true),
              Flexible(
                child: Text(
                  entry.pattern,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.footnote
                      .of(context, emphasized: true)
                      .copyWith(color: colorScheme.onSurface),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
