import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/core/widgets/reading_panel.dart';
import 'package:sakina_swipe/features/duas/domain/dua_chapter.dart';
import 'package:sakina_swipe/features/duas/presentation/widgets/dua_block_view.dart';
import 'package:sakina_swipe/features/settings/domain/app_settings.dart';

/// One numbered item of a chapter.
class DuaEntryPanel extends StatelessWidget {
  const DuaEntryPanel({
    required this.chapter,
    required this.entry,
    required this.position,
    required this.settings,
    super.key,
  });

  final DuaChapter chapter;
  final DuaEntry entry;

  /// One-based place of [entry] in [chapter].
  final int position;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final theme = settings.readingTheme;

    return ReadingPanel(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TagLabel(
                  label: 'Hisn al-Muslim ${entry.reference}',
                  background: theme.tagBackground,
                  foreground: theme.text,
                ),
                Text(
                  '$position / ${chapter.entries.length}',
                  style: AppTypography.bodySm.copyWith(color: theme.mutedText),
                ),
              ],
            ),
          ),
          for (final section in entry.sections) ...[
            if (section.label != null) _sectionTitle(section),
            for (final block in section.blocks)
              DuaBlockView(
                chapter: chapter,
                entry: entry,
                block: block,
                settings: settings,
              ),
          ],
        ],
      ),
    );
  }

  Widget _sectionTitle(DuaSection section) {
    final theme = settings.readingTheme;
    final label = section.label!;
    final condition = section.condition;
    final addsDetail =
        condition != null && condition.toLowerCase() != label.toLowerCase();

    return Column(
      children: [
        Divider(color: theme.border),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.labelLg.copyWith(color: theme.accent),
        ),
        if (addsDetail)
          Text(
            condition,
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: theme.mutedText),
          ),
      ],
    );
  }
}
