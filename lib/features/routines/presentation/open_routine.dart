import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/routines/presentation/routine_player_screen.dart';

/// Starts or resumes [routine]. A finished routine that is recited several
/// times a day starts over.
Future<void> openRoutine(BuildContext context, RoutineKind routine) async {
  final progress = context.read<DailyProgressController>();
  final navigator = Navigator.of(context);
  if (routine.repeatsThroughDay && progress.summaryOf(routine).isComplete) {
    await progress.resetRoutine(routine);
  }
  await navigator.push(RoutinePlayerScreen.route(routine));
}
