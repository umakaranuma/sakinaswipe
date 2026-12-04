import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/reading_theme_picker.dart';

/// Text layer switches and theme choice. Shared by onboarding and settings.
class ReadingPreferences extends StatelessWidget {
  const ReadingPreferences({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SettingsController>();
    final settings = controller.settings;

    Widget layer(String label, bool value, ValueChanged<bool> onChanged) {
      return SwitchListTile(
        title: Text(label),
        value: value,
        onChanged: onChanged,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              layer(
                'Arabic',
                settings.showArabic,
                (value) => controller.setTextLayers(arabic: value),
              ),
              layer(
                'Transliteration',
                settings.showTransliteration,
                (value) => controller.setTextLayers(transliteration: value),
              ),
              layer(
                'English translation',
                settings.showTranslation,
                (value) => controller.setTextLayers(translation: value),
              ),
            ],
          ),
        ),
        ReadingThemePicker(
          themes: ReadingTheme.values,
          selected: settings.readingTheme,
          onSelected: controller.setReadingTheme,
        ),
      ],
    );
  }
}
