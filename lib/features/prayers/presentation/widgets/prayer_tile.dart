import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/prayers/application/prayers_controller.dart';
import 'package:sakina_swipe/features/prayers/domain/prayer.dart';
import 'package:sakina_swipe/features/prayers/presentation/prayer_actions.dart';

/// One prayer of today: tick it off, or tap to change it.
class PrayerTile extends StatelessWidget {
  const PrayerTile({
    required this.prayer,
    required this.isPrayed,
    required this.isNext,
    super.key,
  });

  final Prayer prayer;
  final bool isPrayed;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      onTap: () => editPrayer(context, prayer),
      color: isPrayed ? AppColors.primaryContainer : AppColors.surfaceCard,
      borderColor: isNext ? AppColors.primary : AppColors.outlineVariant,
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          IconButton(
            tooltip: isPrayed
                ? 'Unmark ${prayer.name}'
                : 'Mark ${prayer.name} as prayed',
            icon: Icon(
              isPrayed ? Icons.check_circle : Icons.circle_outlined,
              color: isPrayed ? AppColors.primary : AppColors.outline,
            ),
            onPressed: () =>
                context.read<PrayersController>().togglePrayed(prayer),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(prayer.name, style: AppTypography.titleSm),
                Text(
                  '${prayer.time.format(context)} · ${prayer.type.label}',
                  style: AppTypography.bodySm,
                ),
              ],
            ),
          ),
          if (isNext) const TagLabel(label: 'Next'),
          IconButton(
            tooltip: prayer.isReminderOn
                ? 'Turn off ${prayer.name} reminder'
                : 'Remind me for ${prayer.name}',
            icon: Icon(
              prayer.isReminderOn
                  ? Icons.notifications_active
                  : Icons.notifications_off_outlined,
              color: prayer.isReminderOn
                  ? AppColors.secondary
                  : AppColors.outline,
            ),
            onPressed: () => savePrayer(
              context,
              prayer.copyWith(isReminderOn: !prayer.isReminderOn),
            ),
          ),
        ],
      ),
    );
  }
}
