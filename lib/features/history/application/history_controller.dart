import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/core/utils/formats.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/history/data/history_repository.dart';
import 'package:sakina_swipe/features/history/domain/activity_summary.dart';
import 'package:sakina_swipe/features/history/domain/day_record.dart';
import 'package:sakina_swipe/features/prayers/application/prayers_controller.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';

/// Keeps a record of each day by watching prayers and recitations. It records
/// for everyone, so the history is already there for someone who takes up Pro.
class HistoryController extends ChangeNotifier {
  HistoryController({
    required this._repository,
    required this._prayers,
    required this._progress,
    this._clock = DateTime.now,
  }) : _days = _repository.load() {
    _prayers.addListener(_record);
    _progress.addListener(_record);
    _record();
  }

  final HistoryRepository _repository;
  final PrayersController _prayers;
  final DailyProgressController _progress;
  final DateTime Function() _clock;
  final Map<String, DayRecord> _days;

  ActivitySummary get summary => ActivitySummary(_days, _clock());

  /// Records by day key, `yyyy-mm-dd`.
  Map<String, DayRecord> get days => Map.unmodifiable(_days);

  /// Takes over a history saved elsewhere.
  Future<void> restore(Map<String, DayRecord> saved) {
    _days
      ..clear()
      ..addAll(saved);
    notifyListeners();
    return _repository.save(_days);
  }

  void _record() {
    final today = dayKey(_clock());
    final earlier = _days[today];
    final next = DayRecord(
      prayersPrayed: _prayers.prayedCount,
      prayersTracked: _prayers.tracked.length,
      // Starting a set over does not undo what was already recited.
      recitations: max(earlier?.recitations ?? 0, _progress.recitationsToday),
      routines: {
        ...?earlier?.routines,
        for (final kind in RoutineKind.values)
          if (_progress.summaryOf(kind).isComplete) kind,
      },
    );
    if (next == earlier || (earlier == null && !next.isActive)) return;

    _days[today] = next;
    notifyListeners();
    unawaited(_repository.save(_days));
  }

  @override
  void dispose() {
    _prayers.removeListener(_record);
    _progress.removeListener(_record);
    super.dispose();
  }
}
