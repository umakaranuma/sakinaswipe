import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/routines/presentation/routine_tile.dart';

/// Titled list of routine tiles.
class RoutineList extends StatelessWidget {
  const RoutineList({required this.routines, super.key});

  final List<RoutineKind> routines;

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<DailyProgressController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Daily Routines',
          trailing: '${routines.length} sets',
        ),
        for (final routine in routines)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: RoutineTile(summary: progress.summaryOf(routine)),
          ),
      ],
    );
  }
}
