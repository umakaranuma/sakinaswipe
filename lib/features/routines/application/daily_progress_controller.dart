import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/core/utils/formats.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/content_catalog.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/routines/data/daily_progress_repository.dart';
import 'package:sakina_swipe/features/routines/domain/routine_summary.dart';

/// Tracks today's recitation counts. Everything resets at midnight.
class DailyProgressController extends ChangeNotifier {
  DailyProgressController({
    required this._repository,
    required this._catalog,
    this._clock = DateTime.now,
  });

  final DailyProgressRepository _repository;
  final ContentCatalog _catalog;
  final DateTime Function() _clock;

  String? _day;
  Map<String, int> _counts = {};

  DateTime get now => _clock();

  int countOf(ContentCard card, RoutineKind? routine) =>
      _todayCounts[_key(card, routine)] ?? 0;

  bool isComplete(ContentCard card, RoutineKind? routine) =>
      countOf(card, routine) >= card.repeatCount;

  /// Every recitation counted today, in and out of routines.
  int get recitationsToday =>
      _todayCounts.values.fold(0, (sum, count) => sum + count);

  /// Today's free counting of [card] on the tasbih, which has no limit.
  int tallyOf(ContentCard card) => _todayCounts[_tallyKey(card)] ?? 0;

  Future<void> tally(ContentCard card) =>
      _write(_tallyKey(card), tallyOf(card) + 1);

  Future<void> resetTally(ContentCard card) => _write(_tallyKey(card), 0);

  /// Today's counts, by where and what was counted.
  Map<String, int> get counts => Map.unmodifiable(_todayCounts);

  /// Takes over today's counts from elsewhere.
  Future<void> restore(Map<String, int> saved) {
    final counts = _todayCounts
      ..clear()
      ..addAll(saved);
    notifyListeners();
    return _repository.save(_day!, counts);
  }

  RoutineSummary summaryOf(RoutineKind routine) {
    final cards = _catalog.forRoutine(routine);
    return RoutineSummary(
      kind: routine,
      cards: cards,
      completedCount: cards.where((card) => isComplete(card, routine)).length,
    );
  }

  /// Records one recitation. Returns `true` if this one completed the card.
  Future<bool> increment(ContentCard card, RoutineKind? routine) async {
    if (isComplete(card, routine)) return false;

    final next = countOf(card, routine) + 1;
    await _write(_key(card, routine), next);
    return next == card.repeatCount;
  }

  Future<void> reset(ContentCard card, RoutineKind? routine) =>
      _write(_key(card, routine), 0);

  /// Starts every card of [routine] over.
  Future<void> resetRoutine(RoutineKind routine) async {
    for (final card in _catalog.forRoutine(routine)) {
      await reset(card, routine);
    }
  }

  Map<String, int> get _todayCounts {
    final today = dayKey(_clock());
    if (today != _day) {
      _day = today;
      _counts = _repository.load(today);
    }
    return _counts;
  }

  Future<void> _write(String key, int count) {
    _todayCounts[key] = count;
    notifyListeners();
    return _repository.save(_day!, _counts);
  }

  static String _tallyKey(ContentCard card) => 'tasbih/${card.id}';

  static String _key(ContentCard card, RoutineKind? routine) =>
      '${routine?.name ?? 'anytime'}/${card.id}';
}
