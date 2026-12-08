import 'package:flutter/material.dart';
import 'package:sakina_swipe/features/prayers/application/prayers_controller.dart';
import 'package:sakina_swipe/features/prayers/domain/prayer.dart';
import 'package:sakina_swipe/features/prayers/domain/preset_prayers.dart';
import 'package:sakina_swipe/features/sync/domain/sync_row.dart';
import 'package:sakina_swipe/features/sync/domain/sync_section.dart';

/// The user's prayer times, preset ones and their own.
class PrayerTimesSection extends SyncSection {
  const PrayerTimesSection(this._controller);

  final PrayersController _controller;

  @override
  String get table => 'prayer_times';

  @override
  List<String> get columns => const [
    'prayer_id',
    'name',
    'type',
    'minute_of_day',
    'is_tracked',
    'is_reminder_on',
  ];

  @override
  String get keyColumn => 'prayer_id';

  @override
  Listenable get changes => _controller;

  @override
  List<SyncRow> read() => [
    for (final prayer in _controller.all)
      {
        'prayer_id': prayer.id,
        'name': prayer.name,
        'type': prayer.type.name,
        'minute_of_day': prayer.minuteOfDay,
        'is_tracked': prayer.isTracked,
        'is_reminder_on': prayer.isReminderOn,
      },
  ];

  @override
  Future<void> write(List<SyncRow> rows) =>
      _controller.restore([for (final row in rows) _prayerOf(row)]);

  @override
  Future<void> clear() => _controller.restore(presetPrayers);

  static Prayer _prayerOf(SyncRow row) {
    final minutes = row['minute_of_day']! as int;
    return Prayer(
      id: row['prayer_id']! as int,
      name: row['name']! as String,
      type: PrayerType.values.asNameMap()[row['type']] ?? PrayerType.custom,
      time: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      isTracked: row['is_tracked']! as bool,
      isReminderOn: row['is_reminder_on']! as bool,
    );
  }
}
