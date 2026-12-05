import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/widgets/disc_tile.dart';
import 'package:sakina_swipe/features/history/application/history_controller.dart';
import 'package:sakina_swipe/features/history/presentation/history_screen.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_feature.dart';
import 'package:sakina_swipe/features/subscription/presentation/pro_gate.dart';
import 'package:sakina_swipe/features/subscription/presentation/widgets/pro_badge.dart';

/// The way into streaks and history, showing the streak to those with Pro.
class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key});

  @override
  Widget build(BuildContext context) {
    final isUnlocked = context.watch<ProController>().allows(
      ProFeature.history,
    );
    final streak = context.watch<HistoryController>().summary.currentStreak;

    return DiscTile(
      leading: const TintedDisc(
        background: AppColors.secondaryContainer,
        child: Icon(Icons.local_fire_department_outlined),
      ),
      title: 'Streaks & history',
      subtitle: isUnlocked
          ? '$streak-day streak'
          : 'See your progress over the weeks',
      trailing: isUnlocked ? const Icon(Icons.chevron_right) : const ProBadge(),
      onTap: () async {
        if (!await ensurePro(context, ProFeature.history)) return;
        if (context.mounted) {
          await Navigator.of(context).push(HistoryScreen.route());
        }
      },
    );
  }
}
