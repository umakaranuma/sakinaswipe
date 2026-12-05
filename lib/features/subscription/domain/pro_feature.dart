import 'package:flutter/foundation.dart';

/// Everything Sakina Pro unlocks. Whatever is not listed here is free.
enum ProFeature {
  themes(
    title: 'Premium reading themes',
    description: 'Four extra looks, on screen and in shared images',
  ),
  plainImages(
    title: 'Images without watermark',
    description: 'Save and share clean cards',
  ),
  history(
    title: 'Streaks & history',
    description: 'Your prayers and Adhkar over the weeks',
  ),
  dailyWidget(
    title: 'Daily dua widget',
    description: 'A short dua on your home screen',
    isAndroidOnly: true,
  );

  const ProFeature({
    required this.title,
    required this.description,
    this.isAndroidOnly = false,
  });

  final String title;
  final String description;
  final bool isAndroidOnly;

  bool isOfferedOn(TargetPlatform platform) =>
      !isAndroidOnly || platform == TargetPlatform.android;
}
