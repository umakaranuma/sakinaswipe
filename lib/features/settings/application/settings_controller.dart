import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/features/onboarding/domain/user_intent.dart';
import 'package:sakina_swipe/features/settings/data/settings_repository.dart';
import 'package:sakina_swipe/features/settings/domain/app_settings.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._repository) : _settings = _repository.load();

  final SettingsRepository _repository;
  AppSettings _settings;

  AppSettings get settings => _settings;

  Future<void> completeOnboarding({UserIntent? intent}) =>
      _update(_settings.copyWith(isOnboardingComplete: true, intent: intent));

  Future<void> setIntent(UserIntent intent) =>
      _update(_settings.copyWith(intent: intent));

  Future<void> setReadingTheme(ReadingTheme theme) =>
      _update(_settings.copyWith(readingTheme: theme));

  Future<void> setTextScale(double scale) => _update(
    _settings.copyWith(
      textScale: scale.clamp(
        AppSettings.minTextScale,
        AppSettings.maxTextScale,
      ),
    ),
  );

  /// Updates which text layers cards show.
  ///
  /// Arabic and translation cannot both be hidden; such a change is ignored.
  Future<void> setTextLayers({
    bool? arabic,
    bool? transliteration,
    bool? translation,
  }) {
    final next = _settings.copyWith(
      showArabic: arabic,
      showTransliteration: transliteration,
      showTranslation: translation,
    );
    if (!next.showArabic && !next.showTranslation) return Future.value();
    return _update(next);
  }

  Future<void> _update(AppSettings next) {
    _settings = next;
    notifyListeners();
    return _repository.save(next);
  }
}
