import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/features/history/domain/activity_summary.dart';

/// The current streak, with the totals of the past month.
class StreakBanner extends StatelessWidget {
  const StreakBanner({required this.summary, super.key});

  final ActivitySummary summary;

  @override
  Widget build(BuildContext context) {
    final streak = summary.currentStreak;
    final soft = AppTypography.bodySm.copyWith(
      color: AppColors.secondaryContainer,
    );
    final strong = AppTypography.headlineMd.copyWith(
      color: AppColors.onPrimary,
    );

    Widget total(String value, String label) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: AppTypography.titleMd.copyWith(color: AppColors.onPrimary),
          ),
          Text(label, textAlign: TextAlign.center, style: soft),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppRadius.lg,
      ),
      child: Column(
        spacing: AppSpacing.xs,
        children: [
          const Icon(
            Icons.local_fire_department,
            size: 36,
            color: AppColors.secondary,
          ),
          Text(
            streak == 1 ? '1-day streak' : '$streak-day streak',
            style: strong,
          ),
          Text('Longest: ${summary.longestStreak}', style: soft),
          const SizedBox(height: AppSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              total('${summary.activeDays}', 'active days'),
              total('${summary.prayers}', 'prayers'),
              total('${summary.routines}', 'Adhkar sets'),
            ],
          ),
          Text('in the last ${ActivitySummary.period} days', style: soft),
        ],
      ),
    );
  }
}
