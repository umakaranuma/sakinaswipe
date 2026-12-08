import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/reminders/data/reminder_repository.dart';
import 'package:sakina_swipe/features/reminders/data/reminder_scheduler.dart';
import 'package:sakina_swipe/features/reminders/domain/reminder.dart';

class RemindersController extends ChangeNotifier {
  RemindersController({required this._repository, required this._scheduler})
    : _reminders = {
        for (final slot in ReminderSlot.values) slot: _repository.load(slot),
      };

  final ReminderRepository _repository;
  final ReminderScheduler _scheduler;
  final Map<ReminderSlot, Reminder> _reminders;

  Reminder reminderFor(ReminderSlot slot) => _reminders[slot]!;

  /// Saves and schedules [reminder].
  ///
  /// Returns `false`, changing nothing, if it needs a notification permission
  /// the user declined.
  Future<bool> update(Reminder reminder) async {
    if (reminder.isEnabled && !await _scheduler.requestPermission()) {
      return false;
    }

    _reminders[reminder.slot] = reminder;
    notifyListeners();
    await _repository.save(reminder);
    await _scheduler.apply(reminder.notification);
    return true;
  }

  /// Takes over reminders saved elsewhere and schedules them. They stay on
  /// even if this device refuses notifications, so the choice is not lost.
  Future<void> restore(List<Reminder> reminders) async {
    for (final reminder in reminders) {
      _reminders[reminder.slot] = reminder;
    }
    notifyListeners();
    if (reminders.any((reminder) => reminder.isEnabled)) {
      await _scheduler.requestPermission();
    }
    for (final reminder in reminders) {
      await _repository.save(reminder);
      await _scheduler.apply(reminder.notification);
    }
  }

  /// Re-registers enabled reminders, e.g. after the time zone changed.
  Future<void> reschedule() async {
    for (final reminder in _reminders.values) {
      if (reminder.isEnabled) await _scheduler.apply(reminder.notification);
    }
  }
}
