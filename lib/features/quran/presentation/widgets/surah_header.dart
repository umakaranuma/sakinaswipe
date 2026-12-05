import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/features/quran/domain/surah.dart';

/// Title panel at the start of a surah, with its opening basmala.
class SurahHeader extends StatelessWidget {
  const SurahHeader({
    required this.surah,
    required this.basmala,
    required this.theme,
    super.key,
  });

  final Surah surah;
  final String? basmala;
  final ReadingTheme theme;

  @override
  Widget build(BuildContext context) {
    final arabic = AppTypography.arabicDisplay.copyWith(color: theme.text);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: theme.gradient,
        borderRadius: AppRadius.lg,
        border: Border.all(color: theme.border),
      ),
      child: Column(
        children: [
          Text(
            surah.arabicName,
            textDirection: TextDirection.rtl,
            style: arabic,
          ),
          Text(
            '${surah.number}. ${surah.name}',
            textAlign: TextAlign.center,
            style: AppTypography.titleMd.copyWith(color: theme.text),
          ),
          Text(
            '${surah.summary} · ${surah.revelation}',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: theme.mutedText),
          ),
          if (basmala case final basmala?) ...[
            Divider(height: AppSpacing.xl, color: theme.border),
            Text(
              basmala,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: arabic.copyWith(fontSize: 24),
            ),
          ],
        ],
      ),
    );
  }
}
