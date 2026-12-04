import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/bookmarks/application/bookmarks_controller.dart';
import 'package:sakina_swipe/features/content/domain/content_catalog.dart';
import 'package:sakina_swipe/features/reminders/application/reminders_controller.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/share/data/share_gateway.dart';
import 'package:sakina_swipe/features/subscription/data/subscription_service.dart';

/// Everything with app-long lifetime. Tests build their own with fakes.
class AppDependencies {
  const AppDependencies({
    required this.catalog,
    required this.settings,
    required this.bookmarks,
    required this.dailyProgress,
    required this.recitation,
    required this.reminders,
    required this.shareGateway,
    required this.subscriptions,
  });

  final ContentCatalog catalog;
  final SettingsController settings;
  final BookmarksController bookmarks;
  final DailyProgressController dailyProgress;
  final RecitationController recitation;
  final RemindersController reminders;
  final ShareGateway shareGateway;
  final SubscriptionService subscriptions;
}
