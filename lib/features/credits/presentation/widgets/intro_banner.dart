import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/brand_mark.dart';

/// The green panel that opens the credits and licences pages.
class IntroBanner extends StatelessWidget {
  const IntroBanner({required this.title, required this.message, super.key});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppRadius.lg,
      ),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          const ExcludeSemantics(child: BrandMark(size: 52)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xxs,
              children: [
                Text(
                  title,
                  style: AppTypography.titleMd.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                Text(
                  message,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.secondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
