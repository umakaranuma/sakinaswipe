import 'package:flutter/material.dart';
import 'package:sakina_swipe/features/reminders/domain/daily_notification.dart';

enum PrayerType {
  obligatory('Obligatory'),
  voluntary('Voluntary'),
  custom('Your own');

  const PrayerType(this.label);

  final String label;
}

/// A time of prayer in the user's day.
@immutable
class Prayer {
  const Prayer({
    required this.id,
    required this.name,
    required this.type,
    required this.time,
    this.isTracked = true,
    this.isReminderOn = false,
  });

  factory Prayer.fromJson(Map<String, Object?> json) {
    final minutes = json['minutes']! as int;
    return Prayer(
      id: json['id']! as int,
      name: json['name']! as String,
      type: PrayerType.values.byName(json['type']! as String),
      time: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      isTracked: json['tracked']! as bool,
      isReminderOn: json['reminder']! as bool,
    );
  }

  /// Also the id of its notification, see [DailyNotification.id].
  final int id;
  final String name;
  final PrayerType type;
  final TimeOfDay time;

  /// Whether it appears in the user's day.
  final bool isTracked;
  final bool isReminderOn;

  bool get isCustom => type == PrayerType.custom;

  int get minuteOfDay => time.hour * 60 + time.minute;

  DailyNotification get notification => DailyNotification(
    id: id,
    title: '$name prayer',
    body: 'It is time for $name.',
    time: time,
    isEnabled: isTracked && isReminderOn,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'minutes': minuteOfDay,
    'tracked': isTracked,
    'reminder': isReminderOn,
  };

  Prayer copyWith({
    String? name,
    TimeOfDay? time,
    bool? isTracked,
    bool? isReminderOn,
  }) {
    return Prayer(
      id: id,
      name: name ?? this.name,
      type: type,
      time: time ?? this.time,
      isTracked: isTracked ?? this.isTracked,
      isReminderOn: isReminderOn ?? this.isReminderOn,
    );
  }
}
