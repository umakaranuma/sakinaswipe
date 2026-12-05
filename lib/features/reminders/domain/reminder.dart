import 'package:flutter/material.dart';
import 'package:sakina_swipe/features/reminders/domain/daily_notification.dart';

/// The daily reminders a user can switch on.
enum ReminderSlot {
  morning(
    title: 'Morning Adhkar',
    message: 'Begin your day with remembrance.',
    icon: Icons.wb_sunny_outlined,
    defaultTime: TimeOfDay(hour: 7, minute: 0),
  ),
  evening(
    title: 'Evening Adhkar',
    message: 'A quiet moment before the day closes.',
    icon: Icons.nightlight_outlined,
    defaultTime: TimeOfDay(hour: 18, minute: 0),
  ),
  sleep(
    title: 'Before Sleep',
    message: 'Close your day with remembrance.',
    icon: Icons.bedtime_outlined,
    defaultTime: TimeOfDay(hour: 21, minute: 30),
  );

  const ReminderSlot({
    required this.title,
    required this.message,
    required this.icon,
    required this.defaultTime,
  });

  final String title;
  final String message;
  final IconData icon;
  final TimeOfDay defaultTime;
}

@immutable
class Reminder {
  const Reminder({
    required this.slot,
    required this.time,
    this.isEnabled = false,
  });

  final ReminderSlot slot;
  final TimeOfDay time;
  final bool isEnabled;

  DailyNotification get notification => DailyNotification(
    id: slot.index,
    title: slot.title,
    body: slot.message,
    time: time,
    isEnabled: isEnabled,
  );

  Reminder copyWith({TimeOfDay? time, bool? isEnabled}) => Reminder(
    slot: slot,
    time: time ?? this.time,
    isEnabled: isEnabled ?? this.isEnabled,
  );
}
