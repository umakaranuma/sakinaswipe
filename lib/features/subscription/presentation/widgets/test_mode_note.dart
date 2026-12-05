import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/features/subscription/domain/billing_setup.dart';

/// Says that purchases are pretend, in builds where they are.
class TestModeNote extends StatelessWidget {
  const TestModeNote({required this.mode, super.key});

  final BillingMode mode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: const BoxDecoration(
        color: AppColors.secondaryContainer,
        borderRadius: AppRadius.md,
      ),
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          const Icon(Icons.science_outlined, color: AppColors.primary),
          Expanded(
            child: Text(
              mode == BillingMode.testStore
                  ? 'Test mode: RevenueCat Test Store. No money is charged.'
                  : 'Test mode: pretend checkout. No money is charged.',
              style: AppTypography.bodySm,
            ),
          ),
        ],
      ),
    );
  }
}
