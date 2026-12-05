import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/features/duas/domain/dua_chapter.dart';
import 'package:sakina_swipe/features/reader/presentation/widgets/remembrance_text.dart';
import 'package:sakina_swipe/features/settings/domain/app_settings.dart';
import 'package:sakina_swipe/features/share/presentation/passage_actions.dart';

/// Draws one block of a book item: words to recite, a note, or a repeat group.
class DuaBlockView extends StatelessWidget {
  const DuaBlockView({
    required this.chapter,
    required this.entry,
    required this.block,
    required this.settings,
    super.key,
  });

  final DuaChapter chapter;
  final DuaEntry entry;
  final DuaBlock block;
  final AppSettings settings;

  ReadingTheme get _theme => settings.readingTheme;

  TextStyle get _noteStyle => AppTypography.bodyMd.copyWith(
    fontSize: 13 * settings.textScale,
    fontStyle: FontStyle.italic,
    color: _theme.mutedText,
  );

  @override
  Widget build(BuildContext context) => switch (block) {
    final DuaRecitation recitation => _recitation(recitation),
    final DuaNote note => _note(note),
    final DuaRepeat repeat => _repeat(repeat),
  };

  Widget _recitation(DuaRecitation recitation) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        if (recitation.speaker case final speaker?)
          Text(
            speaker,
            textAlign: TextAlign.center,
            style: AppTypography.labelLg.copyWith(color: _theme.accent),
          ),
        RemembranceText(text: recitation, settings: settings, theme: _theme),
        for (final instruction in recitation.blanks)
          Text('…… $instruction', style: _noteStyle),
        Row(
          children: [
            if (recitation.times > 1)
              TagLabel(
                label: 'Say ${recitation.times} times',
                background: _theme.tagBackground,
                foreground: _theme.text,
              ),
            const Spacer(),
            PassageActions(
              passage: chapter.passageOf(recitation, entry),
              color: _theme.accent,
            ),
          ],
        ),
      ],
    );
  }

  Widget _note(DuaNote note) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xs,
    children: [
      if (note.arabic case final arabic? when settings.showArabic)
        Text(
          arabic,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.center,
          style: AppTypography.arabicDisplay.copyWith(
            fontSize: 20 * settings.textScale,
            color: _theme.mutedText,
          ),
        ),
      Text(note.text, style: _noteStyle),
    ],
  );

  Widget _repeat(DuaRepeat repeat) => Container(
    padding: const EdgeInsets.all(AppSpacing.sm),
    decoration: BoxDecoration(
      borderRadius: AppRadius.sm,
      border: Border.all(color: _theme.accent),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(
          'Go through this ${repeat.times} times',
          textAlign: TextAlign.center,
          style: AppTypography.labelLg.copyWith(color: _theme.accent),
        ),
        for (final inner in repeat.blocks)
          DuaBlockView(
            chapter: chapter,
            entry: entry,
            block: inner,
            settings: settings,
          ),
      ],
    ),
  );
}
