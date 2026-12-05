import 'package:sakina_swipe/features/reminders/domain/daily_notification.dart';

/// Delivers reminders through the operating system.
abstract interface class ReminderScheduler {
  /// Asks for notification permission. Returns whether it is granted.
  Future<bool> requestPermission();

  /// Schedules [notification] to repeat daily, or cancels it when disabled.
  Future<void> apply(DailyNotification notification);
}
