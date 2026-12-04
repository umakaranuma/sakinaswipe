import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';

/// Single-choice option row with a trailing check mark.
class SelectionTile extends StatelessWidget {
  const SelectionTile({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
    this.icon,
    this.badge,
    this.isBadgeOnTop = false,
    this.selectedColor = AppColors.surfaceCard,
    super.key,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;
  final String? badge;
  final bool isBadgeOnTop;
  final Color selectedColor;

  Widget get _badge => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs / 2),
    child: TagLabel(label: badge!),
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      button: true,
      child: SurfaceCard(
        onTap: onTap,
        color: isSelected ? selectedColor : AppColors.surfaceCard,
        borderColor: isSelected ? AppColors.primary : AppColors.outlineVariant,
        child: Row(
          children: [
            if (icon != null) ...[
              CircleAvatar(
                radius: 18,
                backgroundColor: isSelected
                    ? AppColors.primaryContainer
                    : AppColors.surfaceContainerLow,
                child: Icon(icon, size: 18, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (badge != null && isBadgeOnTop) _badge,
                  Text(title, style: AppTypography.titleSm),
                  if (badge != null && !isBadgeOnTop) _badge,
                  const SizedBox(height: AppSpacing.xxs / 2),
                  Text(subtitle, style: AppTypography.bodySm),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: isSelected ? AppColors.primary : AppColors.outlineVariant,
            ),
          ],
        ),
      ),
    );
  }
}
