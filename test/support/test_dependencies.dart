import 'dart:convert';
import 'dart:io';

import 'package:sakina_swipe/app/app_dependencies.dart';
import 'package:sakina_swipe/features/audio/application/downloads_controller.dart';
import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/audio/domain/recitation_source.dart';
import 'package:sakina_swipe/features/bookmarks/application/bookmarks_controller.dart';
import 'package:sakina_swipe/features/bookmarks/data/bookmark_repository.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/content_catalog.dart';
import 'package:sakina_swipe/features/prayers/application/prayers_controller.dart';
import 'package:sakina_swipe/features/prayers/data/prayer_repository.dart';
import 'package:sakina_swipe/features/reminders/application/reminders_controller.dart';
import 'package:sakina_swipe/features/reminders/data/reminder_repository.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/routines/data/daily_progress_repository.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/settings/data/settings_repository.dart';
import 'package:sakina_swipe/features/subscription/data/placeholder_subscription_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

/// The library that ships with the app.
ContentCatalog loadBundledCatalog() {
  final source = File('assets/data/cards.json').readAsStringSync();
  return ContentCatalog([
    for (final entry in jsonDecode(source) as List<Object?>)
      ContentCard.fromJson(entry! as Map<String, Object?>),
  ]);
}

Future<SharedPreferences> emptyPreferences() {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

/// The real app graph with platform boundaries replaced by fakes.
Future<AppDependencies> testDependencies() async {
  final preferences = await emptyPreferences();
  final catalog = loadBundledCatalog();
  final cache = FakeRecitationCache();
  const source = RecitationSource(cdnBaseUrl: 'https://cdn.test');
  final recitation = RecitationController(
    player: FakeRecitationPlayer(),
    cache: cache,
    source: source,
  );

  return AppDependencies(
    catalog: catalog,
    settings: SettingsController(SettingsRepository(preferences)),
    bookmarks: BookmarksController(BookmarkRepository(preferences)),
    dailyProgress: DailyProgressController(
      repository: DailyProgressRepository(preferences),
      catalog: catalog,
      clock: () => DateTime(2026, 1, 15, 8),
    ),
    recitation: recitation,
    downloads: DownloadsController(
      catalog: catalog,
      cache: cache,
      source: source,
      playback: recitation,
    ),
    prayers: PrayersController(
      repository: PrayerRepository(preferences),
      scheduler: FakeReminderScheduler(),
      clock: () => DateTime(2026, 1, 15, 8),
    ),
    reminders: RemindersController(
      repository: ReminderRepository(preferences),
      scheduler: FakeReminderScheduler(),
    ),
    shareGateway: FakeShareGateway(),
    subscriptions: const PlaceholderSubscriptionService(),
  );
}
