import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';

class BenefitList extends StatelessWidget {
  const BenefitList({required this.benefits, super.key});

  final List<String> benefits;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.sm,
      children: [
        for (final benefit in benefits)
          Row(
            spacing: AppSpacing.sm,
            children: [
              const Icon(Icons.check, size: 18, color: AppColors.primary),
              Expanded(child: Text(benefit, style: AppTypography.bodyMd)),
            ],
          ),
      ],
    );
  }
}
