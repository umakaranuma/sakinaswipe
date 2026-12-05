import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/core/utils/formats.dart';
import 'package:sakina_swipe/features/history/domain/day_record.dart';

/// One calendar day and what was done on it, if anything.
typedef CalendarDay = ({DateTime date, DayRecord? record});

/// Streaks and totals worked out from the recorded days, as of [today].
@immutable
class ActivitySummary {
  ActivitySummary(this._days, DateTime today)
    // Calendar arithmetic in UTC, where every day is 24 hours long.
    : today = DateTime.utc(today.year, today.month, today.day);

  /// The days the totals look back over.
  static const period = 30;

  final Map<String, DayRecord> _days;
  final DateTime today;

  /// Days in a row up to today. A day not yet begun does not break it.
  int get currentStreak {
    var day = _isActive(today) ? today : _before(today, 1);
    var length = 0;
    while (_isActive(day)) {
      length++;
      day = _before(day, 1);
    }
    return length;
  }

  int get longestStreak {
    var longest = 0;
    for (final key in _days.keys) {
      var day = DateTime.parse('${key}T00:00:00Z');
      // Count only from the first day of each run.
      if (!_isActive(day) || _isActive(_before(day, 1))) continue;
      var length = 0;
      while (_isActive(day)) {
        length++;
        day = day.add(const Duration(days: 1));
      }
      if (length > longest) longest = length;
    }
    return longest;
  }

  int get activeDays => _recent.where((day) => day.record!.isActive).length;

  int get prayers =>
      _recent.fold(0, (sum, day) => sum + day.record!.prayersPrayed);

  int get routines =>
      _recent.fold(0, (sum, day) => sum + day.record!.routines.length);

  /// Whole weeks, Monday first, ending with the week of today. Days still to
  /// come are left out.
  List<CalendarDay> calendar({int weeks = 5}) {
    final monday = _before(today, today.weekday - DateTime.monday);
    final first = _before(monday, 7 * (weeks - 1));
    return [
      for (
        var day = first;
        !day.isAfter(today);
        day = day.add(const Duration(days: 1))
      )
        (date: day, record: _record(day)),
    ];
  }

  /// The latest days with something done, newest first.
  List<CalendarDay> latest(int count) => [
    for (var back = 0; back < period; back++)
      if (_record(_before(today, back)) case final record? when record.isActive)
        (date: _before(today, back), record: record),
  ].take(count).toList();

  Iterable<CalendarDay> get _recent => [
    for (var back = 0; back < period; back++)
      if (_record(_before(today, back)) case final record?)
        (date: _before(today, back), record: record),
  ];

  DayRecord? _record(DateTime day) => _days[dayKey(day)];

  bool _isActive(DateTime day) => _record(day)?.isActive ?? false;

  static DateTime _before(DateTime day, int days) =>
      day.subtract(Duration(days: days));
}
