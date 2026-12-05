import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/features/content/domain/layered_text.dart';
import 'package:sakina_swipe/features/settings/domain/app_settings.dart';

/// The layers of a text (Arabic, transliteration, translation), laid out
/// according to the user's reading preferences.
class RemembranceText extends StatelessWidget {
  const RemembranceText({
    required this.text,
    required this.settings,
    required this.theme,
    this.showTransliteration = true,
    this.arabicAlign = TextAlign.center,
    this.translationAlign = TextAlign.start,
    super.key,
  });

  final LayeredText text;
  final AppSettings settings;
  final ReadingTheme theme;

  /// Allows a surface to omit transliteration regardless of preferences.
  final bool showTransliteration;
  final TextAlign arabicAlign;
  final TextAlign translationAlign;

  @override
  Widget build(BuildContext context) {
    final scale = settings.textScale;
    final transliteration = text.transliteration;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (settings.showArabic)
          Text(
            text.arabic,
            textDirection: TextDirection.rtl,
            textAlign: arabicAlign,
            style: AppTypography.arabicDisplay.copyWith(
              fontSize: AppTypography.arabicDisplay.fontSize! * scale,
              color: theme.text,
            ),
          ),
        if (showTransliteration &&
            settings.showTransliteration &&
            transliteration != null)
          Text(
            transliteration,
            textAlign: translationAlign,
            style: AppTypography.bodySm.copyWith(
              fontSize: 13 * scale,
              height: 1.5,
              fontStyle: FontStyle.italic,
              color: theme.mutedText,
            ),
          ),
        if (settings.showTranslation)
          Text(
            text.translation,
            textAlign: translationAlign,
            style: AppTypography.bodyMd.copyWith(
              fontSize: 16 * scale,
              color: theme.text,
            ),
          ),
      ],
    );
  }
}
