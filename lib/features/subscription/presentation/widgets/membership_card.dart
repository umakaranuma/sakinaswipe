import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/brand_mark.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_status.dart';

/// The green panel that shows whether the user has Pro, and invites those who
/// have not.
class MembershipCard extends StatelessWidget {
  const MembershipCard({required this.status, this.onTap, super.key});

  final ProStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final title = status.isPro ? 'Sakina Pro is active' : 'Unlock Sakina Pro';

    // One node of its own, so a screen reader does not fold the neighbouring
    // text into this button.
    return MergeSemantics(
      child: Material(
        color: AppColors.primary,
        borderRadius: AppRadius.lg,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                const ExcludeSemantics(child: BrandMark(size: 44)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.titleSm.copyWith(
                          color: AppColors.onPrimary,
                        ),
                      ),
                      Text(
                        _detail,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.secondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  const Icon(Icons.chevron_right, color: AppColors.onPrimary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _detail {
    if (!status.isPro) return 'Themes, clean images, streaks and more';

    final date = status.expiresAt?.toLocal().toIso8601String().substring(0, 10);
    if (date == null) return 'Thank you for your support';
    return status.willRenew ? 'Renews on $date' : 'Ends on $date';
  }
}
