import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:sakina_swipe/app/app_dependencies.dart';
import 'package:sakina_swipe/features/audio/application/downloads_controller.dart';
import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/audio/domain/recitation_source.dart';
import 'package:sakina_swipe/features/auth/application/auth_controller.dart';
import 'package:sakina_swipe/features/bookmarks/application/bookmarks_controller.dart';
import 'package:sakina_swipe/features/bookmarks/data/bookmark_repository.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/content_catalog.dart';
import 'package:sakina_swipe/features/credits/data/licence_repository.dart';
import 'package:sakina_swipe/features/daily_widget/application/daily_widget_sync.dart';
import 'package:sakina_swipe/features/daily_widget/domain/widget_entry.dart';
import 'package:sakina_swipe/features/duas/data/dua_book_parser.dart';
import 'package:sakina_swipe/features/duas/data/dua_book_repository.dart';
import 'package:sakina_swipe/features/duas/domain/dua_book.dart';
import 'package:sakina_swipe/features/history/application/history_controller.dart';
import 'package:sakina_swipe/features/history/data/history_repository.dart';
import 'package:sakina_swipe/features/prayers/application/prayers_controller.dart';
import 'package:sakina_swipe/features/prayers/data/prayer_repository.dart';
import 'package:sakina_swipe/features/quran/application/reading_position_controller.dart';
import 'package:sakina_swipe/features/quran/data/quran_parser.dart';
import 'package:sakina_swipe/features/quran/data/quran_repository.dart';
import 'package:sakina_swipe/features/quran/data/reading_position_repository.dart';
import 'package:sakina_swipe/features/quran/domain/quran.dart';
import 'package:sakina_swipe/features/reminders/application/reminders_controller.dart';
import 'package:sakina_swipe/features/reminders/data/reminder_repository.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/routines/data/daily_progress_repository.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/settings/data/settings_repository.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';
import 'package:sakina_swipe/features/subscription/data/local_test_subscription_service.dart';
import 'package:sakina_swipe/features/subscription/data/subscription_service.dart';
import 'package:sakina_swipe/features/subscription/data/unavailable_subscription_service.dart';
import 'package:sakina_swipe/features/subscription/presentation/test_checkout_sheet.dart';
import 'package:sakina_swipe/features/sync/application/sync_controller.dart';
import 'package:sakina_swipe/features/sync/application/sync_sections.dart';
import 'package:sakina_swipe/features/sync/data/sync_ledger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_cloud_store.dart';
import 'fakes.dart';

/// The library that ships with the app.
ContentCatalog loadBundledCatalog() {
  final source = File('assets/data/cards.json').readAsStringSync();
  return ContentCatalog([
    for (final entry in jsonDecode(source) as List<Object?>)
      ContentCard.fromJson(entry! as Map<String, Object?>),
  ]);
}

String _read(String path) => File(path).readAsStringSync();

/// The Quran that ships with the app, parsed once for all tests.
Quran loadBundledQuran() => _quran;

final _quran = parseQuran(
  metadata: _read(AssetQuranRepository.metadataPath),
  arabic: _read(AssetQuranRepository.arabicPath),
  translation: _read(AssetQuranRepository.translationPath),
);

/// The dua book that ships with the app, parsed once for all tests.
DuaBook loadBundledDuaBook() => _duaBook;

final _duaBook = parseDuaBook(_read(AssetDuaBookRepository.assetPath));

Future<SharedPreferences> emptyPreferences() {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

/// Builds the billing service of a test app.
typedef TestBilling =
    SubscriptionService Function(
      SharedPreferences preferences,
      GlobalKey<NavigatorState> navigator,
    );

/// Development billing with its real pretend checkout.
SubscriptionService localTestBilling(
  SharedPreferences preferences,
  GlobalKey<NavigatorState> navigator,
) => LocalTestSubscriptionService(
  preferences: preferences,
  checkout: (plan) => showTestCheckout(navigator.currentContext!, plan),
);

/// The real app graph with platform boundaries replaced by fakes. Without
/// [billing] nothing can be bought, as in a release without store keys. The
/// user is signed in unless [accounts] says otherwise. Each call is a device of
/// its own; give two the same [cloud] to share an account. Nothing syncs until
/// asked to.
Future<AppDependencies> testDependencies({
  TestBilling? billing,
  FakeAuthService? accounts,
  FakeCloudStore? cloud,
}) async {
  final preferences = await emptyPreferences();
  final navigatorKey = GlobalKey<NavigatorState>();
  final authService =
      accounts ?? FakeAuthService(signedIn: FakeAuthService.defaultAccount);
  final pro = ProController(
    billing?.call(preferences, navigatorKey) ??
        UnavailableSubscriptionService(),
    accounts: authService.account,
  );
  final catalog = loadBundledCatalog();
  final cache = FakeRecitationCache();
  const source = RecitationSource(cdnBaseUrl: 'https://cdn.test');
  final recitation = RecitationController(
    player: FakeRecitationPlayer(),
    cache: cache,
    source: source,
  );

  final dailyProgress = DailyProgressController(
    repository: DailyProgressRepository(preferences),
    catalog: catalog,
    clock: () => DateTime(2026, 1, 15, 8),
  );
  final prayers = PrayersController(
    repository: PrayerRepository(preferences),
    scheduler: FakeReminderScheduler(),
    clock: () => DateTime(2026, 1, 15, 8),
  );

  final history = HistoryController(
    repository: HistoryRepository(preferences),
    prayers: prayers,
    progress: dailyProgress,
    clock: () => DateTime(2026, 1, 15, 8),
  );
  final settings = SettingsController(
    SettingsRepository(preferences),
    access: pro,
  );
  final bookmarks = BookmarksController(BookmarkRepository(preferences));
  final readingPosition = ReadingPositionController(
    ReadingPositionRepository(preferences),
  );
  final reminders = RemindersController(
    repository: ReminderRepository(preferences),
    scheduler: FakeReminderScheduler(),
  );

  return AppDependencies(
    sync: SyncController(
      accounts: authService.account,
      store: cloud ?? FakeCloudStore(),
      ledger: SyncLedger(preferences),
      sections: syncSections(
        settings: settings,
        bookmarks: bookmarks,
        readingPosition: readingPosition,
        reminders: reminders,
        prayers: prayers,
        dailyProgress: dailyProgress,
        history: history,
        clock: () => DateTime(2026, 1, 15, 8),
      ),
    ),
    catalog: catalog,
    navigatorKey: navigatorKey,
    pro: pro,
    auth: AuthController(authService),
    history: history,
    dailyWidget: DailyWidgetSync(
      pro: pro,
      gateway: FakeHomeWidgetGateway(),
      entries: widgetEntries(catalog),
    ),
    settings: settings,
    bookmarks: bookmarks,
    dailyProgress: dailyProgress,
    recitation: recitation,
    downloads: DownloadsController(
      catalog: catalog,
      cache: cache,
      source: source,
      playback: recitation,
    ),
    quran: FakeQuranRepository(loadBundledQuran()),
    duaBook: FakeDuaBookRepository(loadBundledDuaBook()),
    readingPosition: readingPosition,
    linkOpener: FakeLinkOpener(),
    licences: RegistryLicenceRepository(entries: fakeLicences),
    prayers: prayers,
    reminders: reminders,
    shareGateway: FakeShareGateway(),
  );
}
