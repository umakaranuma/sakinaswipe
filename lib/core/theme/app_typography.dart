import 'package:flutter/painting.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';

/// Type scale from the design system: Lato for UI, Amiri for Arabic.
abstract final class AppTypography {
  static const latin = 'Lato';
  static const arabic = 'Amiri';

  static const headlineMd = TextStyle(
    fontFamily: latin,
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
    color: AppColors.onSurface,
  );

  static const titleMd = TextStyle(
    fontFamily: latin,
    fontSize: 18,
    height: 26 / 18,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
  );

  static const titleSm = TextStyle(
    fontFamily: latin,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
  );

  static const bodyMd = TextStyle(
    fontFamily: latin,
    fontSize: 14,
    height: 21 / 14,
    color: AppColors.onSurfaceVariant,
  );

  static const bodySm = TextStyle(
    fontFamily: latin,
    fontSize: 12,
    height: 17 / 12,
    color: AppColors.onSurfaceVariant,
  );

  static const labelLg = TextStyle(
    fontFamily: latin,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
  );

  static const labelSm = TextStyle(
    fontFamily: latin,
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurfaceVariant,
  );

  static const arabicDisplay = TextStyle(
    fontFamily: arabic,
    fontSize: 28,
    height: 1.9,
    color: AppColors.onSurface,
  );
}
