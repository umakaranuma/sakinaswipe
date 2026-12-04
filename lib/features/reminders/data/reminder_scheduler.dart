import 'package:sakina_swipe/features/reminders/domain/reminder.dart';

/// Delivers reminders through the operating system.
abstract interface class ReminderScheduler {
  /// Asks for notification permission. Returns whether it is granted.
  Future<bool> requestPermission();

  /// Schedules [reminder] to repeat daily, or cancels it when disabled.
  Future<void> apply(Reminder reminder);
}
