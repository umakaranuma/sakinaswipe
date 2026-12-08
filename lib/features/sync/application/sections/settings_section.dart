import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/features/onboarding/domain/user_intent.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/settings/domain/app_settings.dart';
import 'package:sakina_swipe/features/sync/domain/sync_row.dart';
import 'package:sakina_swipe/features/sync/domain/sync_section.dart';

/// Reading preferences. Whether onboarding was seen stays with the device.
class SettingsSection extends SyncSection {
  const SettingsSection(this._controller);

  final SettingsController _controller;

  @override
  String get table => 'user_settings';

  @override
  List<String> get columns => const [
    'intent',
    'reading_theme',
    'text_size',
    'show_arabic',
    'show_transliteration',
    'show_translation',
  ];

  @override
  Listenable get changes => _controller;

  @override
  List<SyncRow> read() {
    final settings = _controller.stored;
    return [
      {
        'intent': settings.intent?.name,
        'reading_theme': settings.readingTheme.name,
        'text_size': (settings.textScale * 100).round(),
        'show_arabic': settings.showArabic,
        'show_transliteration': settings.showTransliteration,
        'show_translation': settings.showTranslation,
      },
    ];
  }

  @override
  Future<void> write(List<SyncRow> rows) async {
    final row = rows.firstOrNull;
    if (row == null) return;
    await _controller.restore(
      AppSettings(
        intent: UserIntent.values.asNameMap()[row['intent']],
        readingTheme:
            ReadingTheme.values.asNameMap()[row['reading_theme']] ??
            const AppSettings().readingTheme,
        textScale: (row['text_size']! as int) / 100,
        showArabic: row['show_arabic']! as bool,
        showTransliteration: row['show_transliteration']! as bool,
        showTranslation: row['show_translation']! as bool,
      ),
    );
  }

  @override
  Future<void> clear() => _controller.restore(const AppSettings());
}
