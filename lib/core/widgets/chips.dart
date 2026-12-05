import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';

/// Selectable filter pill.
class FilterPill extends StatelessWidget {
  const FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
    super.key,
  });

  final String label;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected ? AppColors.primary : AppColors.surfaceCard,
        shape: StadiumBorder(
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.outlineVariant,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.xxs + 2,
              children: [
                if (icon != null) Icon(icon, size: 15, color: _foreground),
                Flexible(
                  child: Text(
                    label,
                    style: AppTypography.labelLg.copyWith(
                      fontSize: 13,
                      color: _foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color get _foreground =>
      isSelected ? AppColors.onPrimary : AppColors.onSurface;
}

/// Small, non-interactive label such as "Popular" or a source reference.
class TagLabel extends StatelessWidget {
  const TagLabel({
    required this.label,
    this.background = AppColors.secondaryContainer,
    this.foreground = AppColors.onSurface,
    this.dotColor,
    super.key,
  });

  final String label;
  final Color background;
  final Color foreground;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.pill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null) ...[
              Icon(Icons.circle, size: 7, color: dotColor),
              const SizedBox(width: AppSpacing.xxs + 2),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSm.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
