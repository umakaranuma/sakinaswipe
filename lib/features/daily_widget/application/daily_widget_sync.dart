import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sakina_swipe/features/daily_widget/data/home_widget_gateway.dart';
import 'package:sakina_swipe/features/daily_widget/domain/widget_entry.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_feature.dart';

/// Keeps the home-screen widget in step with the user's membership.
class DailyWidgetSync {
  DailyWidgetSync({
    required this._pro,
    required this._gateway,
    required this._entries,
  }) {
    _pro.addListener(_changed);
  }

  final ProController _pro;
  final HomeWidgetGateway _gateway;
  final List<WidgetEntry> _entries;

  /// Sends the current state. A failure only leaves the widget out of date.
  Future<void> push() async {
    try {
      await _gateway.update(
        isUnlocked: _pro.allows(ProFeature.dailyWidget),
        lockAt: _pro.status.endsAt,
        entries: _entries,
      );
    } on PlatformException catch (error) {
      debugPrint('Could not update the widget: $error');
    } on MissingPluginException catch (error) {
      debugPrint('This build has no widget: $error');
    }
  }

  /// Asks to add the widget to the home screen.
  Future<bool> pin() async {
    await push();
    try {
      return await _gateway.pin();
    } on PlatformException catch (error) {
      debugPrint('Could not add the widget: $error');
      return false;
    }
  }

  void _changed() => unawaited(push());

  void dispose() => _pro.removeListener(_changed);
}
