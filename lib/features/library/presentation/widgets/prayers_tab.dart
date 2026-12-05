import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/history/presentation/history_tile.dart';
import 'package:sakina_swipe/features/prayers/application/prayers_controller.dart';
import 'package:sakina_swipe/features/prayers/presentation/manage_prayers_screen.dart';
import 'package:sakina_swipe/features/prayers/presentation/widgets/prayer_tile.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/routines/presentation/routine_tile.dart';

/// Today's prayers, and the Adhkar that follow them.
class PrayersTab extends StatelessWidget {
  const PrayersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PrayersController>();
    final progress = context.watch<DailyProgressController>();
    final prayers = controller.tracked;
    final next = controller.next;
    final prayed = controller.prayedCount;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        SectionHeader(
          title: "Today's prayers",
          trailing: '$prayed of ${prayers.length} prayed',
        ),
        LinearProgressIndicator(
          value: prayers.isEmpty ? 0 : prayed / prayers.length,
          color: AppColors.secondary,
          backgroundColor: AppColors.outlineVariant,
          borderRadius: AppRadius.pill,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (prayers.isEmpty)
          const EmptyState(
            icon: Icons.mosque_outlined,
            title: 'No prayers chosen',
            message: 'Switch on the prayers you keep.',
          ),
        for (final prayer in prayers)
          Padding(
            key: ValueKey(prayer.id),
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: PrayerTile(
              prayer: prayer,
              isPrayed: controller.isPrayed(prayer),
              isNext: prayer.id == next?.id,
            ),
          ),
        const SizedBox(height: AppSpacing.xs),
        PrimaryButton(
          label: 'Customise my prayers',
          onPressed: () =>
              Navigator.of(context).push(ManagePrayersScreen.route()),
        ),
        const SectionHeader(title: 'After each prayer'),
        RoutineTile(summary: progress.summaryOf(RoutineKind.afterPrayer)),
        const SizedBox(height: AppSpacing.sm),
        const HistoryTile(),
      ],
    );
  }
}
