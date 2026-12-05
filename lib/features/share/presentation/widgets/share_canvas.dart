import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/config/app_config.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/core/widgets/brand_mark.dart';
import 'package:sakina_swipe/features/content/domain/passage.dart';
import 'package:sakina_swipe/features/reader/presentation/widgets/remembrance_text.dart';
import 'package:sakina_swipe/features/settings/domain/app_settings.dart';

/// The artwork that gets exported. It has a fixed width so the image looks the
/// same on every device, and grows in height for longer texts.
class ShareCanvas extends StatelessWidget {
  const ShareCanvas({
    required this.passage,
    required this.settings,
    required this.theme,
    this.showsWatermark = true,
    super.key,
  });

  static const width = 360.0;
  static const minHeight = 450.0;

  final Passage passage;
  final AppSettings settings;
  final ReadingTheme theme;

  /// The app's mark and name. The reference, which carries the credits of the
  /// text, is always shown.
  final bool showsWatermark;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: width,
        constraints: const BoxConstraints(minHeight: minHeight),
        decoration: BoxDecoration(gradient: theme.gradient),
        child: Stack(
          children: [
            if (showsWatermark)
              Positioned.fill(
                child: Center(
                  child: BrandWatermark(size: 260, color: theme.accent),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: _content,
            ),
          ],
        ),
      ),
    );
  }

  Widget get _content {
    final mutedStyle = AppTypography.bodySm.copyWith(color: theme.mutedText);

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: minHeight - 2 * AppSpacing.xl,
        minWidth: double.infinity,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              Container(width: 20, height: 2, color: theme.accent),
              Flexible(
                child: Text(
                  passage.heading,
                  textAlign: TextAlign.center,
                  style: mutedStyle,
                ),
              ),
              Container(width: 20, height: 2, color: theme.accent),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: RemembranceText(
              text: passage,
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
              Text(
                passage.reference,
                textAlign: TextAlign.center,
                style: mutedStyle,
              ),
              if (showsWatermark) ...[Divider(color: theme.border), _signature],
            ],
          ),
        ],
      ),
    );
  }

  /// The visible watermark: who the image came from.
  Widget get _signature => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: AppSpacing.xs,
    children: [
      const BrandMark(size: 32),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppConfig.appName,
            style: AppTypography.labelLg.copyWith(color: theme.text),
          ),
          Text(
            AppConfig.tagline,
            style: AppTypography.labelSm.copyWith(color: theme.mutedText),
          ),
        ],
      ),
    ],
  );
}
