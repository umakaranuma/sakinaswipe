import 'package:flutter/material.dart';
import 'package:sakina_swipe/features/reminders/application/reminders_controller.dart';
import 'package:sakina_swipe/features/reminders/domain/reminder.dart';
import 'package:sakina_swipe/features/sync/domain/sync_row.dart';
import 'package:sakina_swipe/features/sync/domain/sync_section.dart';

/// The daily practice reminders.
class RemindersSection extends SyncSection {
  const RemindersSection(this._controller);

  final RemindersController _controller;

  @override
  String get table => 'reminders';

  @override
  List<String> get columns => const ['slot', 'minute_of_day', 'is_enabled'];

  @override
  String get keyColumn => 'slot';

  @override
  Listenable get changes => _controller;

  @override
  List<SyncRow> read() => [
    for (final slot in ReminderSlot.values)
      _rowOf(_controller.reminderFor(slot)),
  ];

  @override
  Future<void> write(List<SyncRow> rows) => _controller.restore([
    for (final row in rows)
      if (ReminderSlot.values.asNameMap()[row['slot']] case final slot?)
        _reminderOf(slot, row),
  ]);

  @override
  Future<void> clear() => _controller.restore([
    for (final slot in ReminderSlot.values)
      Reminder(slot: slot, time: slot.defaultTime),
  ]);

  static SyncRow _rowOf(Reminder reminder) => {
    'slot': reminder.slot.name,
    'minute_of_day': reminder.time.hour * 60 + reminder.time.minute,
    'is_enabled': reminder.isEnabled,
  };

  static Reminder _reminderOf(ReminderSlot slot, SyncRow row) {
    final minutes = row['minute_of_day']! as int;
    return Reminder(
      slot: slot,
      time: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      isEnabled: row['is_enabled']! as bool,
    );
  }
}
