import 'package:flutter/painting.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';

/// Visual themes for remembrance cards, both on screen and in shared images.
enum ReadingTheme {
  parchment(
    label: 'Parchment',
    background: AppColors.surfaceCard,
    backgroundEnd: Color(0xFFFBF8F0),
    text: AppColors.onSurface,
    mutedText: AppColors.onSurfaceVariant,
    accent: AppColors.secondary,
    tagBackground: AppColors.primaryContainer,
    border: AppColors.outlineVariant,
  ),
  emeraldNight(
    label: 'Emerald Night',
    background: AppColors.primary,
    backgroundEnd: Color(0xFF0F2A1F),
    text: Color(0xFFF7F5EF),
    mutedText: Color(0xFFBFD1C6),
    accent: Color(0xFFD9B872),
    tagBackground: Color(0xFF2A5743),
    border: Color(0xFF2F5C48),
  ),
  warmSand(
    label: 'Warm Sand',
    isPro: true,
    background: AppColors.secondaryContainer,
    backgroundEnd: Color(0xFFEFE1C4),
    text: Color(0xFF3B2F1B),
    mutedText: Color(0xFF75654A),
    accent: Color(0xFF9A7430),
    tagBackground: Color(0xFFEDE0C6),
    border: Color(0xFFE6D8BC),
  ),
  midnightCalm(
    label: 'Midnight Calm',
    isPro: true,
    background: Color(0xFF1D2B45),
    backgroundEnd: Color(0xFF0E1628),
    text: Color(0xFFEEF1F8),
    mutedText: Color(0xFFAAB6CF),
    accent: Color(0xFFD9B872),
    tagBackground: Color(0xFF2B3C5E),
    border: Color(0xFF33466C),
  ),
  roseDawn(
    label: 'Rose Dawn',
    isPro: true,
    background: Color(0xFFFBEDEA),
    backgroundEnd: Color(0xFFF4D9D3),
    text: Color(0xFF4A2A2A),
    mutedText: Color(0xFF7D5A58),
    accent: Color(0xFFA85C5C),
    tagBackground: Color(0xFFF3DBD6),
    border: Color(0xFFEBCBC5),
  ),
  oliveGrove(
    label: 'Olive Grove',
    isPro: true,
    background: Color(0xFFEEF0E0),
    backgroundEnd: Color(0xFFDCE1C4),
    text: Color(0xFF2E3621),
    mutedText: Color(0xFF5E6749),
    accent: Color(0xFF6F742A),
    tagBackground: Color(0xFFE0E5CB),
    border: Color(0xFFD2D8B8),
  );

  const ReadingTheme({
    required this.label,
    required this.background,
    required this.backgroundEnd,
    required this.text,
    required this.mutedText,
    required this.accent,
    required this.tagBackground,
    required this.border,
    this.isPro = false,
  });

  final String label;

  /// Whether the theme needs Sakina Pro.
  final bool isPro;
  final Color background;

  /// The colour [background] fades into on large surfaces.
  final Color backgroundEnd;
  final Color text;
  final Color mutedText;
  final Color accent;
  final Color tagBackground;
  final Color border;

  Gradient get gradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [background, backgroundEnd],
  );
}
