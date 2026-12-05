import 'package:flutter/material.dart';

/// A notification that repeats every day at the same time.
@immutable
class DailyNotification {
  const DailyNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.isEnabled,
  });

  /// Identifies the notification to the system, so it must be unique across
  /// the app. Routine reminders use 0-99, prayers 100 and up.
  final int id;
  final String title;
  final String body;
  final TimeOfDay time;
  final bool isEnabled;
}
