import 'package:flutter/widgets.dart';
import 'package:sakina_swipe/features/audio/application/downloads_controller.dart';
import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/auth/application/auth_controller.dart';
import 'package:sakina_swipe/features/bookmarks/application/bookmarks_controller.dart';
import 'package:sakina_swipe/features/content/domain/content_catalog.dart';
import 'package:sakina_swipe/features/credits/data/licence_repository.dart';
import 'package:sakina_swipe/features/credits/data/link_opener.dart';
import 'package:sakina_swipe/features/daily_widget/application/daily_widget_sync.dart';
import 'package:sakina_swipe/features/duas/data/dua_book_repository.dart';
import 'package:sakina_swipe/features/history/application/history_controller.dart';
import 'package:sakina_swipe/features/prayers/application/prayers_controller.dart';
import 'package:sakina_swipe/features/quran/application/reading_position_controller.dart';
import 'package:sakina_swipe/features/quran/data/quran_repository.dart';
import 'package:sakina_swipe/features/reminders/application/reminders_controller.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/share/data/share_gateway.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';
import 'package:sakina_swipe/features/sync/application/sync_controller.dart';

/// Everything with app-long lifetime. Tests build their own with fakes.
class AppDependencies {
  const AppDependencies({
    required this.catalog,
    required this.settings,
    required this.bookmarks,
    required this.dailyProgress,
    required this.recitation,
    required this.downloads,
    required this.quran,
    required this.duaBook,
    required this.readingPosition,
    required this.linkOpener,
    required this.licences,
    required this.prayers,
    required this.reminders,
    required this.shareGateway,
    required this.pro,
    required this.auth,
    required this.sync,
    required this.history,
    required this.dailyWidget,
    required this.navigatorKey,
  });

  final ContentCatalog catalog;
  final SettingsController settings;
  final BookmarksController bookmarks;
  final DailyProgressController dailyProgress;
  final RecitationController recitation;
  final DownloadsController downloads;
  final QuranRepository quran;
  final DuaBookRepository duaBook;
  final ReadingPositionController readingPosition;
  final LinkOpener linkOpener;
  final LicenceRepository licences;
  final PrayersController prayers;
  final RemindersController reminders;
  final ShareGateway shareGateway;
  final ProController pro;
  final AuthController auth;
  final SyncController sync;
  final HistoryController history;
  final DailyWidgetSync dailyWidget;

  /// Lets the test checkout open over whatever screen asked for a purchase.
  final GlobalKey<NavigatorState> navigatorKey;
}
