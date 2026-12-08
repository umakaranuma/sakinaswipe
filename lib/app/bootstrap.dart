import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:sakina_swipe/app/app_dependencies.dart';
import 'package:sakina_swipe/core/config/app_config.dart';
import 'package:sakina_swipe/features/audio/application/downloads_controller.dart';
import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/audio/data/recitation_cache.dart';
import 'package:sakina_swipe/features/audio/data/recitation_player.dart';
import 'package:sakina_swipe/features/audio/domain/recitation_source.dart';
import 'package:sakina_swipe/features/auth/application/auth_controller.dart';
import 'package:sakina_swipe/features/auth/data/auth_service.dart';
import 'package:sakina_swipe/features/auth/data/supabase_auth_service.dart';
import 'package:sakina_swipe/features/auth/data/unavailable_auth_service.dart';
import 'package:sakina_swipe/features/bookmarks/application/bookmarks_controller.dart';
import 'package:sakina_swipe/features/bookmarks/data/bookmark_repository.dart';
import 'package:sakina_swipe/features/content/data/card_repository.dart';
import 'package:sakina_swipe/features/credits/data/licence_repository.dart';
import 'package:sakina_swipe/features/credits/data/link_opener.dart';
import 'package:sakina_swipe/features/daily_widget/application/daily_widget_sync.dart';
import 'package:sakina_swipe/features/daily_widget/data/home_widget_gateway.dart';
import 'package:sakina_swipe/features/daily_widget/domain/widget_entry.dart';
import 'package:sakina_swipe/features/duas/data/dua_book_repository.dart';
import 'package:sakina_swipe/features/history/application/history_controller.dart';
import 'package:sakina_swipe/features/history/data/history_repository.dart';
import 'package:sakina_swipe/features/prayers/application/prayers_controller.dart';
import 'package:sakina_swipe/features/prayers/data/prayer_repository.dart';
import 'package:sakina_swipe/features/quran/application/reading_position_controller.dart';
import 'package:sakina_swipe/features/quran/data/quran_repository.dart';
import 'package:sakina_swipe/features/quran/data/reading_position_repository.dart';
import 'package:sakina_swipe/features/reminders/application/reminders_controller.dart';
import 'package:sakina_swipe/features/reminders/data/local_notification_scheduler.dart';
import 'package:sakina_swipe/features/reminders/data/reminder_repository.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/routines/data/daily_progress_repository.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/settings/data/settings_repository.dart';
import 'package:sakina_swipe/features/share/data/share_gateway.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';
import 'package:sakina_swipe/features/subscription/data/local_test_subscription_service.dart';
import 'package:sakina_swipe/features/subscription/data/revenue_cat_subscription_service.dart';
import 'package:sakina_swipe/features/subscription/data/subscription_service.dart';
import 'package:sakina_swipe/features/subscription/data/unavailable_subscription_service.dart';
import 'package:sakina_swipe/features/subscription/domain/billing_setup.dart';
import 'package:sakina_swipe/features/subscription/presentation/test_checkout_sheet.dart';
import 'package:sakina_swipe/features/sync/application/sync_controller.dart';
import 'package:sakina_swipe/features/sync/application/sync_sections.dart';
import 'package:sakina_swipe/features/sync/data/cloud_store.dart';
import 'package:sakina_swipe/features/sync/data/supabase_cloud_store.dart';
import 'package:sakina_swipe/features/sync/data/sync_ledger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Composition root: the only place that picks concrete implementations.
Future<AppDependencies> bootstrap() async {
  registerFontLicences();

  final preferences = await SharedPreferences.getInstance();
  final catalog = await AssetCardRepository().loadCatalog();
  final scheduler = LocalNotificationScheduler();
  final navigatorKey = GlobalKey<NavigatorState>();
  final (accounts, cloud) = await _accounts();
  final pro = ProController(
    _billing(preferences, navigatorKey),
    accounts: accounts.account,
  );
  // Must not delay or block the first frame.
  unawaited(pro.start());
  final dailyWidget = DailyWidgetSync(
    pro: pro,
    gateway: const PlatformHomeWidgetGateway(),
    entries: widgetEntries(catalog),
  );
  unawaited(dailyWidget.push());
  final reminders = RemindersController(
    repository: ReminderRepository(preferences),
    scheduler: scheduler,
  );
  final prayers = PrayersController(
    repository: PrayerRepository(preferences),
    scheduler: scheduler,
  );
  unawaited(_reschedule(reminders, prayers));
  final dailyProgress = DailyProgressController(
    repository: DailyProgressRepository(preferences),
    catalog: catalog,
  );

  final recitationCache = DiskRecitationCache();
  const recitationSource = RecitationSource(cdnBaseUrl: AppConfig.audioBaseUrl);
  final recitation = RecitationController(
    player: JustAudioRecitationPlayer(),
    cache: recitationCache,
    source: recitationSource,
  );

  final history = HistoryController(
    repository: HistoryRepository(preferences),
    prayers: prayers,
    progress: dailyProgress,
  );
  final settings = SettingsController(
    SettingsRepository(preferences),
    access: pro,
  );
  final bookmarks = BookmarksController(BookmarkRepository(preferences));
  final readingPosition = ReadingPositionController(
    ReadingPositionRepository(preferences),
  );
  final sync = SyncController(
    accounts: accounts.account,
    store: cloud,
    ledger: SyncLedger(preferences),
    sections: syncSections(
      settings: settings,
      bookmarks: bookmarks,
      readingPosition: readingPosition,
      reminders: reminders,
      prayers: prayers,
      dailyProgress: dailyProgress,
      history: history,
    ),
  );
  _keepSynced(sync);

  return AppDependencies(
    catalog: catalog,
    navigatorKey: navigatorKey,
    pro: pro,
    auth: AuthController(accounts),
    dailyWidget: dailyWidget,
    sync: sync,
    history: history,
    settings: settings,
    bookmarks: bookmarks,
    dailyProgress: dailyProgress,
    recitation: recitation,
    downloads: DownloadsController(
      catalog: catalog,
      cache: recitationCache,
      source: recitationSource,
      playback: recitation,
    ),
    reminders: reminders,
    prayers: prayers,
    quran: AssetQuranRepository(),
    duaBook: AssetDuaBookRepository(),
    readingPosition: readingPosition,
    linkOpener: const ExternalLinkOpener(),
    licences: RegistryLicenceRepository(),
    shareGateway: const PlatformShareGateway(),
  );
}

/// Accounts, and the users' data with them, live in Supabase when this build
/// knows the project, and nowhere otherwise.
Future<(AuthService, CloudStore?)> _accounts() async {
  if (!AppConfig.hasSupabase) return (UnavailableAuthService(), null);
  try {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabasePublishableKey,
    );
    final client = Supabase.instance.client;
    return (SupabaseAuthService(client), SupabaseCloudStore(client));
  } on Exception catch (error) {
    debugPrint('Accounts are unavailable: $error');
    return (UnavailableAuthService(), null);
  }
}

/// Syncs from now on, also when the user comes back to the app or leaves it.
void _keepSynced(SyncController sync) {
  sync.start();
  AppLifecycleListener(
    onResume: () => unawaited(sync.syncNow()),
    onPause: () => unawaited(sync.syncNow()),
  );
}

/// Chooses how this build takes payments, from the keys it was built with.
SubscriptionService _billing(
  SharedPreferences preferences,
  GlobalKey<NavigatorState> navigator,
) {
  final setup = BillingSetup.resolve(
    isDebug: kDebugMode,
    testKey: AppConfig.revenueCatTestKey,
    storeKey: defaultTargetPlatform == TargetPlatform.iOS
        ? AppConfig.revenueCatIosKey
        : AppConfig.revenueCatAndroidKey,
  );
  return switch (setup.mode) {
    BillingMode.store || BillingMode.testStore => RevenueCatSubscriptionService(
      setup: setup,
      entitlement: AppConfig.proEntitlement,
      preferences: preferences,
    ),
    BillingMode.localTest => LocalTestSubscriptionService(
      preferences: preferences,
      checkout: (plan) => showTestCheckout(navigator.currentContext!, plan),
    ),
    BillingMode.unavailable => UnavailableSubscriptionService(),
  };
}

Future<void> _reschedule(
  RemindersController reminders,
  PrayersController prayers,
) async {
  try {
    await reminders.reschedule();
    await prayers.reschedule();
  } on Exception catch (error) {
    debugPrint('Could not reschedule reminders: $error');
  }
}
