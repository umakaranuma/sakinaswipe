import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/core/widgets/reading_panel.dart';
import 'package:sakina_swipe/features/quran/domain/surah.dart';
import 'package:sakina_swipe/features/quran/domain/verse.dart';
import 'package:sakina_swipe/features/reader/presentation/widgets/remembrance_text.dart';
import 'package:sakina_swipe/features/settings/domain/app_settings.dart';
import 'package:sakina_swipe/features/share/presentation/passage_actions.dart';

class VerseTile extends StatelessWidget {
  const VerseTile({
    required this.surah,
    required this.verse,
    required this.settings,
    super.key,
  });

  final Surah surah;
  final Verse verse;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final theme = settings.readingTheme;

    return ReadingPanel(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TagLabel(
                label: '${verse.ref}',
                background: theme.tagBackground,
                foreground: theme.text,
              ),
              PassageActions(
                passage: verse.toPassage(surah),
                color: theme.accent,
              ),
            ],
          ),
          RemembranceText(
            text: verse,
            settings: settings,
            theme: theme,
            arabicAlign: TextAlign.start,
          ),
        ],
      ),
    );
  }
}
