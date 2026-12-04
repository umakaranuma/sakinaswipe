import 'package:flutter/material.dart';
import 'package:sakina_swipe/features/reminders/domain/reminder.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReminderRepository {
  ReminderRepository(this._preferences);

  final SharedPreferences _preferences;

  Reminder load(ReminderSlot slot) {
    final minutes = _preferences.getInt(_timeKey(slot));
    return Reminder(
      slot: slot,
      time: minutes == null
          ? slot.defaultTime
          : TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      isEnabled: _preferences.getBool(_enabledKey(slot)) ?? false,
    );
  }

  Future<void> save(Reminder reminder) async {
    final Reminder(:slot, :time, :isEnabled) = reminder;
    await _preferences.setInt(_timeKey(slot), time.hour * 60 + time.minute);
    await _preferences.setBool(_enabledKey(slot), isEnabled);
  }

  static String _timeKey(ReminderSlot slot) => 'reminder_${slot.name}_minutes';
  static String _enabledKey(ReminderSlot slot) =>
      'reminder_${slot.name}_enabled';
}
