import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';

/// Segmented progress indicator.
class StepProgress extends StatelessWidget {
  const StepProgress({required this.current, required this.total, super.key});

  /// Zero-based index of the current step.
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step ${current + 1} of $total',
      child: Row(
        spacing: AppSpacing.xxs,
        children: [
          for (var step = 0; step < total; step++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 28,
              height: 3,
              decoration: BoxDecoration(
                color: step <= current
                    ? AppColors.primary
                    : AppColors.outlineVariant,
                borderRadius: AppRadius.pill,
              ),
            ),
        ],
      ),
    );
  }
}
