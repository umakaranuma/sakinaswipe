import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/quran/domain/surah.dart';
import 'package:sakina_swipe/features/quran/domain/verse.dart';

/// Takes the reader back to where they stopped.
class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({
    required this.surah,
    required this.ref,
    required this.onTap,
    super.key,
  });

  final Surah surah;
  final VerseRef ref;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      color: AppColors.primary,
      borderColor: AppColors.primary,
      onTap: onTap,
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          const Icon(Icons.auto_stories, color: AppColors.secondaryContainer),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Continue reading',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.secondaryContainer,
                  ),
                ),
                Text(
                  '${surah.name} $ref',
                  style: AppTypography.titleSm.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.onPrimary),
        ],
      ),
    );
  }
}
