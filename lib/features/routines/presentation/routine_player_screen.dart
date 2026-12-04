import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/reader/presentation/card_deck.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';

/// Guided pass through one routine, resuming at the first unfinished card.
class RoutinePlayerScreen extends StatefulWidget {
  const RoutinePlayerScreen({required this.routine, super.key});

  static Route<void> route(RoutineKind routine) =>
      MaterialPageRoute(builder: (_) => RoutinePlayerScreen(routine: routine));

  final RoutineKind routine;

  @override
  State<RoutinePlayerScreen> createState() => _RoutinePlayerScreenState();
}

class _RoutinePlayerScreenState extends State<RoutinePlayerScreen> {
  late final int _startIndex = _firstUnfinishedIndex();

  int _firstUnfinishedIndex() {
    final progress = context.read<DailyProgressController>();
    final cards = progress.summaryOf(widget.routine).cards;
    final index = cards.indexWhere(
      (card) => !progress.isComplete(card, widget.routine),
    );
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    final summary = context.watch<DailyProgressController>().summaryOf(
      widget.routine,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.routine.title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(28),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Column(
              spacing: AppSpacing.xxs,
              children: [
                Text(
                  summary.isComplete
                      ? 'Completed for today'
                      : '${summary.completedCount} of ${summary.totalCount} '
                            'completed',
                  style: AppTypography.bodySm,
                ),
                LinearProgressIndicator(
                  value: summary.progress,
                  color: AppColors.secondary,
                  backgroundColor: AppColors.outlineVariant,
                  borderRadius: AppRadius.pill,
                ),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: CardDeck(
          cards: summary.cards,
          routine: widget.routine,
          initialIndex: _startIndex,
        ),
      ),
    );
  }
}
