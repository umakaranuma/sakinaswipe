import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/app/app_dependencies.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/features/auth/domain/account.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/history/domain/day_record.dart';
import 'package:sakina_swipe/features/prayers/domain/prayer.dart';
import 'package:sakina_swipe/features/quran/domain/verse.dart';
import 'package:sakina_swipe/features/reminders/domain/reminder.dart';
import 'package:sakina_swipe/features/sync/application/sync_controller.dart';

import '../../support/fake_cloud_store.dart';
import '../../support/fakes.dart';
import '../../support/test_dependencies.dart';

void main() {
  const userId = 'user-1';
  late FakeCloudStore cloud;

  setUp(() => cloud = FakeCloudStore());

  /// A phone signed in to the shared account.
  Future<AppDependencies> phone({FakeAuthService? accounts}) =>
      testDependencies(cloud: cloud, accounts: accounts);

  Prayer prayerNamed(AppDependencies app, String name) =>
      app.prayers.all.firstWhere((prayer) => prayer.name == name);

  Future<void> sync(AppDependencies app) async =>
      expect(await app.sync.syncNow(), isTrue);

  test('a new phone gets everything the account holds', () async {
    final first = await phone();
    final fajr = prayerNamed(first, 'Fajr');
    final card = first.catalog.forRoutine(RoutineKind.morning).first;
    await first.settings.setTextScale(1.2);
    await first.settings.setTextLayers(transliteration: false);
    await first.bookmarks.toggle('a');
    await first.bookmarks.toggle('b');
    await first.readingPosition.markRead(const VerseRef(2, 255));
    await first.reminders.update(
      const Reminder(
        slot: ReminderSlot.evening,
        time: TimeOfDay(hour: 19, minute: 15),
        isEnabled: true,
      ),
    );
    await first.prayers.save(
      fajr.copyWith(time: const TimeOfDay(hour: 4, minute: 40)),
    );
    await first.prayers.save(first.prayers.draft().copyWith(name: 'Night'));
    await first.prayers.togglePrayed(fajr);
    await first.dailyProgress.increment(card, RoutineKind.morning);
    await sync(first);

    final second = await phone();
    await sync(second);

    expect(second.settings.settings.textScale, 1.2);
    expect(second.settings.settings.showTransliteration, isFalse);
    expect(second.bookmarks.ids, ['b', 'a']);
    expect(second.readingPosition.lastRead, const VerseRef(2, 255));
    final evening = second.reminders.reminderFor(ReminderSlot.evening);
    expect(evening.time, const TimeOfDay(hour: 19, minute: 15));
    expect(evening.isEnabled, isTrue);
    expect(
      prayerNamed(second, 'Fajr').time,
      const TimeOfDay(hour: 4, minute: 40),
    );
    expect(prayerNamed(second, 'Night').isCustom, isTrue);
    expect(second.prayers.isPrayed(prayerNamed(second, 'Fajr')), isTrue);
    expect(second.dailyProgress.countOf(card, RoutineKind.morning), 1);
    expect(second.history.days['2026-01-15']?.prayersPrayed, 1);
  });

  test('what is removed on one phone is removed on the other', () async {
    final first = await phone();
    await first.bookmarks.toggle('a');
    await first.prayers.save(first.prayers.draft().copyWith(name: 'Night'));
    await first.prayers.togglePrayed(prayerNamed(first, 'Fajr'));
    await sync(first);
    final second = await phone();
    await sync(second);

    await first.bookmarks.toggle('a');
    await first.prayers.remove(prayerNamed(first, 'Night'));
    await first.prayers.togglePrayed(prayerNamed(first, 'Fajr'));
    await sync(first);
    await sync(second);

    expect(second.bookmarks.ids, isEmpty);
    expect(second.prayers.all.map((p) => p.name), isNot(contains('Night')));
    expect(second.prayers.prayedCount, 0);
    expect(cloud.rows('daily_ticks', userId), isEmpty);
  });

  test('ticks and saved cards of two phones add up', () async {
    final first = await phone();
    final second = await phone();
    await sync(first);
    await sync(second);

    await first.prayers.togglePrayed(prayerNamed(first, 'Fajr'));
    await first.bookmarks.toggle('a');
    await second.prayers.togglePrayed(prayerNamed(second, 'Dhuhr'));
    await second.bookmarks.toggle('b');
    await sync(first);
    await sync(second);
    await sync(first);

    for (final app in [first, second]) {
      expect(app.prayers.prayedCount, 2);
      expect(app.bookmarks.ids, unorderedEquals(['a', 'b']));
    }
  });

  test('data made before signing in joins the account', () async {
    final first = await phone();
    await first.bookmarks.toggle('from-account');
    await first.settings.setTextScale(1.3);
    await sync(first);

    final accounts = FakeAuthService();
    final second = await phone(accounts: accounts);
    await second.bookmarks.toggle('made-signed-out');
    await second.settings.setTextScale(0.9);
    expect(await second.sync.syncNow(), isFalse);

    accounts.signInAs(FakeAuthService.defaultAccount);
    await sync(second);

    expect(second.bookmarks.ids, ['made-signed-out', 'from-account']);
    expect(second.settings.settings.textScale, 1.3);
  });

  test('past days keep the most either side saw', () async {
    final first = await phone();
    await first.history.restore({
      '2026-01-14': const DayRecord(
        prayersPrayed: 5,
        prayersTracked: 5,
        recitations: 3,
        routines: {RoutineKind.morning},
      ),
    });
    await sync(first);

    final second = await phone();
    await second.history.restore({
      '2026-01-14': const DayRecord(
        prayersPrayed: 2,
        prayersTracked: 5,
        recitations: 10,
        routines: {RoutineKind.evening},
      ),
    });
    await sync(second);

    expect(
      second.history.days['2026-01-14'],
      const DayRecord(
        prayersPrayed: 5,
        prayersTracked: 5,
        recitations: 10,
        routines: {RoutineKind.morning, RoutineKind.evening},
      ),
    );
  });

  test('a Pro theme is backed up even while it is locked', () async {
    final first = await phone();
    await first.settings.restore(
      first.settings.stored.copyWith(readingTheme: ReadingTheme.midnightCalm),
    );
    await sync(first);

    expect(
      cloud.rows('user_settings', userId).single['reading_theme'],
      ReadingTheme.midnightCalm.name,
    );
  });

  test('another person on the phone gets none of the first one', () async {
    final accounts = FakeAuthService(signedIn: FakeAuthService.defaultAccount);
    final app = await phone(accounts: accounts);
    await app.bookmarks.toggle('private');
    await app.prayers.togglePrayed(prayerNamed(app, 'Fajr'));
    await sync(app);

    await accounts.signOut();
    accounts.signInAs(const Account(id: 'user-2', email: 'other@test.dev'));
    await sync(app);

    expect(app.bookmarks.ids, isEmpty);
    expect(app.prayers.prayedCount, 0);
    expect(app.history.days, isEmpty);
    expect(cloud.rows('bookmarks', 'user-2').single['card_ids'], isEmpty);
    expect(cloud.rows('bookmarks', userId).single['card_ids'], ['private']);
  });

  test('forgetting clears the phone but not the account', () async {
    final app = await phone();
    await app.bookmarks.toggle('a');
    await app.prayers.save(app.prayers.draft().copyWith(name: 'Night'));
    await sync(app);

    await app.sync.forget();

    expect(app.bookmarks.ids, isEmpty);
    expect(app.prayers.all.map((p) => p.name), isNot(contains('Night')));
    expect(cloud.rows('bookmarks', userId).single['card_ids'], ['a']);
  });

  test('without internet nothing is lost, and it syncs later', () async {
    final app = await phone();
    cloud.isOffline = true;
    await app.bookmarks.toggle('a');

    expect(await app.sync.syncNow(), isFalse);
    expect(app.sync.status, SyncStatus.failed);
    expect(app.bookmarks.ids, ['a']);

    cloud.isOffline = false;
    await sync(app);
    expect(app.sync.status, SyncStatus.idle);
    expect(cloud.rows('bookmarks', userId).single['card_ids'], ['a']);
  });
}
