import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/features/onboarding/domain/user_intent.dart';
import 'package:sakina_swipe/features/settings/data/settings_repository.dart';
import 'package:sakina_swipe/features/settings/domain/app_settings.dart';
import 'package:sakina_swipe/features/subscription/domain/feature_access.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_feature.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._repository, {required this._access})
    : _settings = _repository.load() {
    _access.addListener(notifyListeners);
  }

  final SettingsRepository _repository;
  final FeatureAccess _access;
  AppSettings _settings;

  /// The preferences in effect. A Pro theme gives way to the free default while
  /// the user has no Pro; the choice itself is kept for when they return.
  AppSettings get settings => _isLocked(_settings.readingTheme)
      ? _settings.copyWith(readingTheme: const AppSettings().readingTheme)
      : _settings;

  /// The preferences as chosen, a locked theme included.
  AppSettings get stored => _settings;

  /// Takes over preferences saved elsewhere. Onboarding stays this device's.
  Future<void> restore(AppSettings saved) => _update(
    saved.copyWith(isOnboardingComplete: _settings.isOnboardingComplete),
  );

  Future<void> completeOnboarding({UserIntent? intent}) =>
      _update(_settings.copyWith(isOnboardingComplete: true, intent: intent));

  Future<void> setIntent(UserIntent intent) =>
      _update(_settings.copyWith(intent: intent));

  /// Ignored for a theme the user may not use.
  Future<void> setReadingTheme(ReadingTheme theme) => _isLocked(theme)
      ? Future.value()
      : _update(_settings.copyWith(readingTheme: theme));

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

  @override
  void dispose() {
    _access.removeListener(notifyListeners);
    super.dispose();
  }

  bool _isLocked(ReadingTheme theme) =>
      theme.isPro && !_access.allows(ProFeature.themes);

  Future<void> _update(AppSettings next) {
    _settings = next;
    notifyListeners();
    return _repository.save(next);
  }
}
