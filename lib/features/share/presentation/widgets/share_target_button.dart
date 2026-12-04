import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';

class ShareTargetButton extends StatelessWidget {
  const ShareTargetButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final foreground = isPrimary ? AppColors.onPrimary : AppColors.onSurface;

    return SurfaceCard(
      onTap: onTap,
      color: isPrimary ? AppColors.primary : AppColors.surfaceCard,
      borderColor: isPrimary ? AppColors.primary : AppColors.outlineVariant,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        spacing: AppSpacing.xxs,
        children: [
          Icon(icon, size: 22, color: foreground),
          Text(label, style: AppTypography.labelSm.copyWith(color: foreground)),
        ],
      ),
    );
  }
}
