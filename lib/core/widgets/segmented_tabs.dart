import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';

/// Pill-shaped tab bar. Must be placed under a [DefaultTabController].
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({required this.labels, super.key});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: AppRadius.pill,
      ),
      child: TabBar(
        dividerHeight: 0,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: const BoxDecoration(
          color: AppColors.primary,
          borderRadius: AppRadius.pill,
        ),
        splashBorderRadius: AppRadius.pill,
        labelColor: AppColors.onPrimary,
        unselectedLabelColor: AppColors.onSurface,
        labelStyle: AppTypography.labelLg.copyWith(fontSize: 13),
        unselectedLabelStyle: AppTypography.labelLg.copyWith(fontSize: 13),
        tabs: [for (final label in labels) Tab(text: label)],
      ),
    );
  }
}
