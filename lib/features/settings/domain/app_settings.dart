import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/features/onboarding/domain/user_intent.dart';

/// User preferences that affect how content is chosen and displayed.
@immutable
class AppSettings {
  const AppSettings({
    this.isOnboardingComplete = false,
    this.intent,
    this.showArabic = true,
    this.showTransliteration = true,
    this.showTranslation = true,
    this.textScale = 1,
    this.readingTheme = ReadingTheme.parchment,
  });

  factory AppSettings.fromJson(Map<String, Object?> json) {
    const defaults = AppSettings();
    return AppSettings(
      isOnboardingComplete:
          json['onboardingComplete'] as bool? ?? defaults.isOnboardingComplete,
      intent: UserIntent.values.asNameMap()[json['intent']],
      showArabic: json['showArabic'] as bool? ?? defaults.showArabic,
      showTransliteration:
          json['showTransliteration'] as bool? ?? defaults.showTransliteration,
      showTranslation:
          json['showTranslation'] as bool? ?? defaults.showTranslation,
      textScale: (json['textScale'] as num?)?.toDouble() ?? defaults.textScale,
      readingTheme:
          ReadingTheme.values.asNameMap()[json['readingTheme']] ??
          defaults.readingTheme,
    );
  }

  static const minTextScale = 0.85;
  static const maxTextScale = 1.4;

  final bool isOnboardingComplete;
  final UserIntent? intent;
  final bool showArabic;
  final bool showTransliteration;
  final bool showTranslation;
  final double textScale;
  final ReadingTheme readingTheme;

  Map<String, Object?> toJson() => {
    'onboardingComplete': isOnboardingComplete,
    'intent': intent?.name,
    'showArabic': showArabic,
    'showTransliteration': showTransliteration,
    'showTranslation': showTranslation,
    'textScale': textScale,
    'readingTheme': readingTheme.name,
  };

  AppSettings copyWith({
    bool? isOnboardingComplete,
    UserIntent? intent,
    bool? showArabic,
    bool? showTransliteration,
    bool? showTranslation,
    double? textScale,
    ReadingTheme? readingTheme,
  }) {
    return AppSettings(
      isOnboardingComplete: isOnboardingComplete ?? this.isOnboardingComplete,
      intent: intent ?? this.intent,
      showArabic: showArabic ?? this.showArabic,
      showTransliteration: showTransliteration ?? this.showTransliteration,
      showTranslation: showTranslation ?? this.showTranslation,
      textScale: textScale ?? this.textScale,
      readingTheme: readingTheme ?? this.readingTheme,
    );
  }
}
