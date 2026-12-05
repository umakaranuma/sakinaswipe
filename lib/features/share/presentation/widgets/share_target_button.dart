import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';

/// Secondary export action: an icon over a short label.
class ShareTargetButton extends StatelessWidget {
  const ShareTargetButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isBusy = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        spacing: AppSpacing.xxs,
        children: [
          SizedBox.square(
            dimension: 22,
            child: isBusy
                ? const CircularProgressIndicator(strokeWidth: 2)
                : Icon(icon, size: 22, color: AppColors.primary),
          ),
          Text(label, style: AppTypography.labelSm),
        ],
      ),
    );
  }
}
