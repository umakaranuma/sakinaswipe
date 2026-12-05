import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/disc_tile.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_feature.dart';
import 'package:sakina_swipe/features/subscription/presentation/feature_icons.dart';

/// What Pro unlocks. [highlight] is the feature the user was reaching for.
class BenefitList extends StatelessWidget {
  const BenefitList({required this.features, this.highlight, super.key});

  final List<ProFeature> features;
  final ProFeature? highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.xxs,
      children: [for (final feature in features) _row(feature)],
    );
  }

  Widget _row(ProFeature feature) {
    final isWanted = feature == highlight;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: isWanted ? AppColors.secondaryContainer : null,
        borderRadius: AppRadius.md,
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          TintedDisc(child: Icon(feature.icon)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(feature.title, style: AppTypography.titleSm),
                Text(feature.description, style: AppTypography.bodySm),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
