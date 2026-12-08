import 'package:sakina_swipe/features/bookmarks/application/bookmarks_controller.dart';
import 'package:sakina_swipe/features/history/application/history_controller.dart';
import 'package:sakina_swipe/features/prayers/application/prayers_controller.dart';
import 'package:sakina_swipe/features/quran/application/reading_position_controller.dart';
import 'package:sakina_swipe/features/reminders/application/reminders_controller.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/sync/application/sections/bookmarks_section.dart';
import 'package:sakina_swipe/features/sync/application/sections/daily_ticks_section.dart';
import 'package:sakina_swipe/features/sync/application/sections/history_section.dart';
import 'package:sakina_swipe/features/sync/application/sections/prayer_times_section.dart';
import 'package:sakina_swipe/features/sync/application/sections/reading_position_section.dart';
import 'package:sakina_swipe/features/sync/application/sections/reminders_section.dart';
import 'package:sakina_swipe/features/sync/application/sections/settings_section.dart';
import 'package:sakina_swipe/features/sync/domain/sync_section.dart';

/// Everything of the user's that follows them to another device.
///
/// The order matters: today's ticks need the prayers they belong to, and the
/// history is made from both, so it comes last.
List<SyncSection> syncSections({
  required SettingsController settings,
  required BookmarksController bookmarks,
  required ReadingPositionController readingPosition,
  required RemindersController reminders,
  required PrayersController prayers,
  required DailyProgressController dailyProgress,
  required HistoryController history,
  DateTime Function() clock = DateTime.now,
}) => [
  SettingsSection(settings),
  BookmarksSection(bookmarks),
  ReadingPositionSection(readingPosition),
  RemindersSection(reminders),
  PrayerTimesSection(prayers),
  DailyTicksSection(prayers, dailyProgress, clock: clock),
  HistorySection(history, clock: clock),
];
