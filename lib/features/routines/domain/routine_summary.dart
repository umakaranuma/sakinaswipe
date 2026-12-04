import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';

/// Today's state of one routine.
@immutable
class RoutineSummary {
  const RoutineSummary({
    required this.kind,
    required this.cards,
    required this.completedCount,
  });

  /// Rough pace used to estimate how long a routine takes.
  static const _secondsPerWord = 0.6;

  final RoutineKind kind;
  final List<ContentCard> cards;
  final int completedCount;

  int get totalCount => cards.length;
  double get progress => cards.isEmpty ? 0 : completedCount / totalCount;
  bool get isStarted => completedCount > 0;
  bool get isComplete => cards.isNotEmpty && completedCount == totalCount;

  int get estimatedMinutes {
    final words = cards.fold(
      0,
      (sum, card) => sum + card.arabic.split(' ').length * card.repeatCount,
    );
    return (words * _secondsPerWord / 60).ceil();
  }
}
