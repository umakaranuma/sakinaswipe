import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/routines/domain/routine_summary.dart';
import 'package:sakina_swipe/features/routines/presentation/open_routine.dart';

/// A routine with today's progress and a button to start or resume it.
class RoutineTile extends StatelessWidget {
  const RoutineTile({required this.summary, super.key});

  final RoutineSummary summary;

  IconData get _icon => switch (summary.kind) {
    RoutineKind.morning => Icons.wb_sunny_outlined,
    RoutineKind.evening => Icons.nights_stay_outlined,
    RoutineKind.sleep => Icons.bedtime_outlined,
    RoutineKind.afterPrayer => Icons.mosque_outlined,
  };

  String get _action {
    if (summary.isComplete) {
      return summary.kind.repeatsThroughDay ? 'Again' : 'Review';
    }
    return summary.isStarted ? 'Resume' : 'Start';
  }

  @override
  Widget build(BuildContext context) {
    void open() => unawaited(openRoutine(context, summary.kind));

    return SurfaceCard(
      onTap: open,
      child: Column(
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              CircleAvatar(
                backgroundColor: AppColors.surfaceContainerLow,
                child: Icon(_icon, size: 20, color: AppColors.primary),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${summary.kind.title} · ~${summary.estimatedMinutes} min',
                      style: AppTypography.titleSm,
                    ),
                    Text(
                      '${summary.completedCount} of ${summary.totalCount} '
                      'completed today',
                      style: AppTypography.bodySm,
                    ),
                  ],
                ),
              ),
              PillButton(
                label: _action,
                isTonal: !summary.isStarted || summary.isComplete,
                onPressed: open,
              ),
            ],
          ),
          LinearProgressIndicator(
            value: summary.progress,
            color: AppColors.secondary,
            backgroundColor: AppColors.surfaceContainerLow,
            borderRadius: AppRadius.pill,
          ),
        ],
      ),
    );
  }
}
