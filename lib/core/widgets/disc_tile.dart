import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';

/// The tinted disc that leads a tile or a card.
class TintedDisc extends StatelessWidget {
  const TintedDisc({
    required this.child,
    this.background = AppColors.primaryContainer,
    super.key,
  });

  /// A disc around a number or an initial.
  TintedDisc.text(
    String text, {
    Color background = AppColors.primaryContainer,
    Key? key,
  }) : this(
         background: background,
         key: key,
         child: Text(
           text,
           style: AppTypography.labelLg.copyWith(
             fontSize: 13,
             color: AppColors.primary,
           ),
         ),
       );

  final Widget child;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: IconTheme.merge(
        data: const IconThemeData(size: 20, color: AppColors.primary),
        child: child,
      ),
    );
  }
}

/// A tappable card of one row: a disc, a title over a subtitle, and optionally
/// something at the end.
class DiscTile extends StatelessWidget {
  const DiscTile({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
    super.key,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          leading,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.titleSm),
                Text(subtitle, style: AppTypography.bodySm),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
