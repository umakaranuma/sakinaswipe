import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/config/app_config.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/reader/presentation/widgets/remembrance_text.dart';
import 'package:sakina_swipe/features/settings/domain/app_settings.dart';

/// The artwork that gets exported. It has a fixed width so the image looks the
/// same on every device, and grows in height for longer texts.
class ShareCanvas extends StatelessWidget {
  const ShareCanvas({
    required this.card,
    required this.heading,
    required this.settings,
    required this.theme,
    super.key,
  });

  static const width = 360.0;
  static const minHeight = 450.0;

  final ContentCard card;

  /// Small label above the text, e.g. "Evening Adhkar".
  final String heading;
  final AppSettings settings;
  final ReadingTheme theme;

  @override
  Widget build(BuildContext context) {
    final footerStyle = AppTypography.bodySm.copyWith(color: theme.mutedText);

    return MediaQuery.withNoTextScaling(
      child: Container(
        width: width,
        constraints: const BoxConstraints(minHeight: minHeight),
        color: theme.background,
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              spacing: AppSpacing.xs,
              children: [
                Container(width: 20, height: 2, color: theme.accent),
                Text(heading, style: footerStyle),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: RemembranceText(
                card: card,
                // The user's font size is for reading, not for the artwork.
                settings: settings.copyWith(textScale: 1),
                theme: theme,
                showTransliteration: false,
                translationAlign: TextAlign.center,
              ),
            ),
            Column(
              spacing: AppSpacing.sm,
              children: [
                Divider(color: theme.border),
                Row(
                  children: [
                    Expanded(child: Text(card.reference, style: footerStyle)),
                    Text(
                      AppConfig.appName,
                      style: AppTypography.labelSm.copyWith(color: theme.text),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
