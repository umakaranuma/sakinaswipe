import 'dart:convert';

import 'package:sakina_swipe/features/history/domain/day_record.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores a short record of each day, on this device only.
class HistoryRepository {
  HistoryRepository(this._preferences);

  static const maxDays = 400;
  static const _key = 'history';

  final SharedPreferences _preferences;

  /// Records by day key, `yyyy-mm-dd`.
  Map<String, DayRecord> load() {
    final source = _preferences.getString(_key);
    if (source == null) return {};

    final json = jsonDecode(source) as Map<String, Object?>;
    return {
      for (final MapEntry(:key, :value) in json.entries)
        key: DayRecord.fromJson(value! as Map<String, Object?>),
    };
  }

  /// Keeps the newest [maxDays] days.
  Future<void> save(Map<String, DayRecord> days) {
    final newest = (days.keys.toList()..sort()).reversed.take(maxDays);
    return _preferences.setString(
      _key,
      jsonEncode({for (final key in newest) key: days[key]!.toJson()}),
    );
  }
}
