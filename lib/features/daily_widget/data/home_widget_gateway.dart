import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sakina_swipe/features/daily_widget/domain/widget_entry.dart';

/// The widget on the phone's home screen.
abstract interface class HomeWidgetGateway {
  /// Hands the widget what to show, and until when it may show it.
  Future<void> update({
    required bool isUnlocked,
    required List<WidgetEntry> entries,
    DateTime? lockAt,
  });

  /// Asks the launcher to add the widget; false if it cannot be asked.
  Future<bool> pin();
}

/// Android only; elsewhere it does nothing. Native side: `DailyDuaChannel.kt`.
class PlatformHomeWidgetGateway implements HomeWidgetGateway {
  const PlatformHomeWidgetGateway();

  static const channel = MethodChannel('com.fynux.sakina/daily_widget');

  bool get _isSupported => defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<void> update({
    required bool isUnlocked,
    required List<WidgetEntry> entries,
    DateTime? lockAt,
  }) async {
    if (!_isSupported) return;
    await channel.invokeMethod<void>('update', {
      'unlocked': isUnlocked,
      'lockAt': lockAt?.millisecondsSinceEpoch,
      'entries': jsonEncode([for (final entry in entries) entry.toJson()]),
    });
  }

  @override
  Future<bool> pin() async =>
      _isSupported && (await channel.invokeMethod<bool>('pin') ?? false);
}
