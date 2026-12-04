import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/widgets/selection_tile.dart';
import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';

class PlanTile extends StatelessWidget {
  const PlanTile({
    required this.plan,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final SubscriptionPlan plan;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SelectionTile(
      title: plan.priceLabel,
      subtitle: plan.description,
      badge: plan.highlight,
      isBadgeOnTop: true,
      isSelected: isSelected,
      selectedColor: AppColors.primaryContainer,
      onTap: onTap,
    );
  }
}
