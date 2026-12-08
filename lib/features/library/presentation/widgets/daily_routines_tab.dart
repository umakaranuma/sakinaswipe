import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/history/presentation/history_tile.dart';
import 'package:sakina_swipe/features/library/presentation/widgets/routine_list.dart';
import 'package:sakina_swipe/features/tasbih/presentation/tasbih_tile.dart';

class DailyRoutinesTab extends StatelessWidget {
  const DailyRoutinesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: const [
        RoutineList(routines: RoutineKind.values),
        SizedBox(height: AppSpacing.sm),
        Text(
          'Progress starts fresh each day.',
          textAlign: TextAlign.center,
          style: AppTypography.bodySm,
        ),
        SizedBox(height: AppSpacing.md),
        TasbihTile(),
        SizedBox(height: AppSpacing.xs),
        HistoryTile(),
      ],
    );
  }
}
