import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/features/prayers/application/prayers_controller.dart';
import 'package:sakina_swipe/features/prayers/data/prayer_repository.dart';
import 'package:sakina_swipe/features/prayers/domain/prayer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fakes.dart';
import '../support/test_dependencies.dart';

void main() {
  late SharedPreferences preferences;
  late FakeReminderScheduler scheduler;
  late DateTime now;

  PrayersController controller() => PrayersController(
    repository: PrayerRepository(preferences),
    scheduler: scheduler,
    clock: () => now,
  );

  setUp(() async {
    preferences = await emptyPreferences();
    scheduler = FakeReminderScheduler();
    now = DateTime(2026, 1, 15, 13);
  });

  Prayer named(PrayersController prayers, String name) =>
      prayers.all.firstWhere((prayer) => prayer.name == name);

  test('starts with the five obligatory prayers', () {
    expect(controller().tracked.map((prayer) => prayer.name), [
      'Fajr',
      'Dhuhr',
      'Asr',
      'Maghrib',
      'Isha',
    ]);
  });

  test('keeps a sixth prayer and its time across launches', () async {
    final prayers = controller();

    await prayers.save(
      named(
        prayers,
        'Tahajjud',
      ).copyWith(isTracked: true, time: const TimeOfDay(hour: 2, minute: 45)),
    );

    final reloaded = controller();
    expect(reloaded.tracked, hasLength(6));
    expect(reloaded.tracked.first.name, 'Tahajjud');
    expect(reloaded.tracked.first.time, const TimeOfDay(hour: 2, minute: 45));
  });

  test('adds and removes a prayer of your own', () async {
    final prayers = controller();

    await prayers.save(prayers.draft().copyWith(name: 'Ishraq'));
    await prayers.save(prayers.draft().copyWith(name: 'Awwabin'));
    final ids = [for (final prayer in prayers.all) prayer.id];
    expect(ids.toSet(), hasLength(ids.length));

    await prayers.remove(named(prayers, 'Ishraq'));
    await prayers.remove(named(prayers, 'Fajr'));

    final names = controller().all.map((prayer) => prayer.name);
    expect(names, containsAll(['Awwabin', 'Fajr']));
    expect(names, isNot(contains('Ishraq')));
  });

  test('ticks reset the next day, and "next" skips prayed ones', () async {
    final prayers = controller();
    expect(prayers.next?.name, 'Asr');

    await prayers.togglePrayed(named(prayers, 'Asr'));

    expect(prayers.prayedCount, 1);
    expect(prayers.next?.name, 'Maghrib');
    now = DateTime(2026, 1, 16, 13);
    expect(prayers.prayedCount, 0);
  });

  test('switching a prayer off cancels its reminder', () async {
    final prayers = controller();
    await prayers.save(named(prayers, 'Fajr').copyWith(isReminderOn: true));
    expect(scheduler.applied.last.isEnabled, isTrue);

    await prayers.save(named(prayers, 'Fajr').copyWith(isTracked: false));

    expect(scheduler.applied.last.isEnabled, isFalse);
  });

  test('changes nothing when permission is declined', () async {
    scheduler.permissionGranted = false;
    final prayers = controller();

    final saved = await prayers.save(
      named(prayers, 'Fajr').copyWith(isReminderOn: true),
    );

    expect(saved, isFalse);
    expect(named(prayers, 'Fajr').isReminderOn, isFalse);
    expect(scheduler.applied, isEmpty);
  });
}
