import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/reminders/application/reminders_controller.dart';
import 'package:sakina_swipe/features/reminders/data/reminder_repository.dart';
import 'package:sakina_swipe/features/reminders/domain/reminder.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/routines/data/daily_progress_repository.dart';
import 'package:sakina_swipe/features/routines/domain/active_routine.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/settings/data/settings_repository.dart';

import '../support/fakes.dart';
import '../support/test_dependencies.dart';

void main() {
  final catalog = loadBundledCatalog();
  final card = catalog.cards.firstWhere((card) => card.repeatCount == 3);

  group('activeRoutineFor', () {
    final bothDaily = catalog.cards.firstWhere(
      (card) =>
          setEquals(card.routines, {RoutineKind.morning, RoutineKind.evening}),
    );

    test('follows the time of day', () {
      RoutineKind? at(int hour) =>
          activeRoutineFor(bothDaily, DateTime(2026, 1, 15, hour));

      expect(at(8), RoutineKind.morning);
      expect(at(16), RoutineKind.evening);
      expect(at(23), RoutineKind.evening);
    });
  });

  group('DailyProgressController', () {
    test('counts per routine and resets the next day', () async {
      final preferences = await emptyPreferences();
      var now = DateTime(2026, 1, 15, 8);
      final progress = DailyProgressController(
        repository: DailyProgressRepository(preferences),
        catalog: catalog,
        clock: () => now,
      );

      expect(await progress.increment(card, RoutineKind.morning), isFalse);
      expect(await progress.increment(card, RoutineKind.morning), isFalse);
      expect(await progress.increment(card, RoutineKind.morning), isTrue);
      expect(await progress.increment(card, RoutineKind.morning), isFalse);

      expect(progress.countOf(card, RoutineKind.morning), 3);
      expect(progress.countOf(card, RoutineKind.evening), 0);
      expect(progress.summaryOf(RoutineKind.morning).completedCount, 1);

      now = DateTime(2026, 1, 16, 8);
      expect(progress.countOf(card, RoutineKind.morning), 0);
    });
  });

  group('SettingsController', () {
    test('never hides both Arabic and translation', () async {
      final repository = SettingsRepository(await emptyPreferences());
      final controller = SettingsController(
        repository,
        access: FakeFeatureAccess(),
      );

      await controller.setTextLayers(arabic: false);
      await controller.setTextLayers(translation: false);

      expect(controller.settings.showTranslation, isTrue);
      expect(repository.load().showArabic, isFalse);
    });

    test('holds a Pro theme back without losing the choice', () async {
      final repository = SettingsRepository(await emptyPreferences());
      final access = FakeFeatureAccess();
      final controller = SettingsController(repository, access: access);

      await controller.setReadingTheme(ReadingTheme.warmSand);
      expect(repository.load().readingTheme, ReadingTheme.parchment);

      access.isUnlocked = true;
      await controller.setReadingTheme(ReadingTheme.warmSand);
      expect(controller.settings.readingTheme, ReadingTheme.warmSand);

      access.isUnlocked = false;
      expect(controller.settings.readingTheme, ReadingTheme.parchment);
      // Changing something else must not write the fallback over the choice.
      await controller.setTextScale(1.2);
      expect(repository.load().readingTheme, ReadingTheme.warmSand);
    });
  });

  group('RemindersController', () {
    test('changes nothing when permission is declined', () async {
      final scheduler = FakeReminderScheduler()..permissionGranted = false;
      final reminders = RemindersController(
        repository: ReminderRepository(await emptyPreferences()),
        scheduler: scheduler,
      );
      final reminder = reminders.reminderFor(ReminderSlot.morning);

      expect(
        await reminders.update(reminder.copyWith(isEnabled: true)),
        isFalse,
      );
      expect(reminders.reminderFor(ReminderSlot.morning).isEnabled, isFalse);
      expect(scheduler.applied, isEmpty);
    });
  });
}
