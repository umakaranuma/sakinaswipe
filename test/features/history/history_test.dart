import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/history/application/history_controller.dart';
import 'package:sakina_swipe/features/history/data/history_repository.dart';
import 'package:sakina_swipe/features/history/domain/activity_summary.dart';
import 'package:sakina_swipe/features/history/domain/day_record.dart';
import 'package:sakina_swipe/features/prayers/application/prayers_controller.dart';
import 'package:sakina_swipe/features/prayers/data/prayer_repository.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/routines/data/daily_progress_repository.dart';

import '../../support/fakes.dart';
import '../../support/test_dependencies.dart';

void main() {
  group('ActivitySummary', () {
    // A run across a month end, a gap, then a shorter run.
    final days = {
      for (final key in [
        '2026-02-26',
        '2026-02-27',
        '2026-02-28',
        '2026-03-01',
        '2026-03-04',
        '2026-03-05',
      ])
        key: const DayRecord(prayersPrayed: 2, prayersTracked: 5),
    };

    ActivitySummary on(int day) =>
        ActivitySummary(days, DateTime(2026, 3, day));

    test('a day not yet begun does not break the streak', () {
      expect(on(5).currentStreak, 2);
      expect(on(6).currentStreak, 2);
      expect(on(7).currentStreak, 0);
      expect(on(6).longestStreak, 4);
    });

    test('totals the past thirty days', () {
      final summary = on(6);
      expect(summary.activeDays, 6);
      expect(summary.prayers, 12);
      expect(summary.latest(2).map((day) => day.date.day), [5, 4]);
    });

    test('lays the calendar out in weeks from Monday up to today', () {
      final calendar = on(6).calendar(weeks: 2);
      expect(calendar.first.date.weekday, DateTime.monday);
      expect(calendar.last.date, DateTime.utc(2026, 3, 6));
      expect(calendar, hasLength(12));
    });
  });

  group('HistoryController', () {
    test('records the day, and keeps a set that was started over', () async {
      final preferences = await emptyPreferences();
      final catalog = loadBundledCatalog();
      var now = DateTime(2026, 1, 15, 8);
      final progress = DailyProgressController(
        repository: DailyProgressRepository(preferences),
        catalog: catalog,
        clock: () => now,
      );
      final prayers = PrayersController(
        repository: PrayerRepository(preferences),
        scheduler: FakeReminderScheduler(),
        clock: () => now,
      );
      HistoryController open() => HistoryController(
        repository: HistoryRepository(preferences),
        prayers: prayers,
        progress: progress,
        clock: () => now,
      );
      final history = open();
      expect(history.summary.latest(1), isEmpty);

      for (final card in catalog.forRoutine(RoutineKind.afterPrayer)) {
        for (var i = 0; i < card.repeatCount; i++) {
          await progress.increment(card, RoutineKind.afterPrayer);
        }
      }
      await prayers.togglePrayed(prayers.tracked.first);
      final recited = progress.recitationsToday;
      await progress.resetRoutine(RoutineKind.afterPrayer);

      final today = history.summary.latest(1).single.record!;
      expect(today.routines, {RoutineKind.afterPrayer});
      expect(today.recitations, recited);
      expect(today.prayersPrayed, 1);

      history.dispose();
      now = DateTime(2026, 1, 16, 8);
      final nextDay = open();
      await prayers.togglePrayed(prayers.tracked.first);
      expect(nextDay.summary.currentStreak, 2);
    });
  });
}
