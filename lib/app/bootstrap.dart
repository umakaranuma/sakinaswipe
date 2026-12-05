import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sakina_swipe/app/app_dependencies.dart';
import 'package:sakina_swipe/core/config/app_config.dart';
import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/audio/data/recitation_cache.dart';
import 'package:sakina_swipe/features/audio/data/recitation_player.dart';
import 'package:sakina_swipe/features/audio/domain/recitation_credit.dart';
import 'package:sakina_swipe/features/audio/domain/recitation_source.dart';
import 'package:sakina_swipe/features/bookmarks/application/bookmarks_controller.dart';
import 'package:sakina_swipe/features/bookmarks/data/bookmark_repository.dart';
import 'package:sakina_swipe/features/content/data/card_repository.dart';
import 'package:sakina_swipe/features/reminders/application/reminders_controller.dart';
import 'package:sakina_swipe/features/reminders/data/local_notification_scheduler.dart';
import 'package:sakina_swipe/features/reminders/data/reminder_repository.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/routines/data/daily_progress_repository.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/settings/data/settings_repository.dart';
import 'package:sakina_swipe/features/share/data/share_gateway.dart';
import 'package:sakina_swipe/features/subscription/data/placeholder_subscription_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Composition root: the only place that picks concrete implementations.
Future<AppDependencies> bootstrap() async {
  _registerAssetLicences();

  final preferences = await SharedPreferences.getInstance();
  final catalog = await AssetCardRepository().loadCatalog();
  final reminders = RemindersController(
    repository: ReminderRepository(preferences),
    scheduler: LocalNotificationScheduler(),
  );
  // Must not delay or block the first frame.
  unawaited(
    reminders.reschedule().onError<Exception>(
      (error, _) => debugPrint('Could not reschedule reminders: $error'),
    ),
  );

  return AppDependencies(
    catalog: catalog,
    settings: SettingsController(SettingsRepository(preferences)),
    bookmarks: BookmarksController(BookmarkRepository(preferences)),
    dailyProgress: DailyProgressController(
      repository: DailyProgressRepository(preferences),
      catalog: catalog,
    ),
    recitation: RecitationController(
      player: JustAudioRecitationPlayer(),
      cache: DiskRecitationCache(),
      source: const RecitationSource(cdnBaseUrl: AppConfig.audioBaseUrl),
    ),
    reminders: reminders,
    shareGateway: const PlatformShareGateway(),
    subscriptions: const PlaceholderSubscriptionService(),
  );
}

/// Adds bundled and downloaded assets to Settings > Licences.
void _registerAssetLicences() {
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks([
      'Recitations',
    ], RecitationCredit.notice);

    for (final family in ['lato', 'amiri']) {
      final text = await rootBundle.loadString('assets/fonts/$family/OFL.txt');
      yield LicenseEntryWithLineBreaks([family], text);
    }
  });
}
