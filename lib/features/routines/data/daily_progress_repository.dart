import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Stores recitation counts for a single day.
class DailyProgressRepository {
  DailyProgressRepository(this._preferences);

  static const _key = 'daily_progress';

  final SharedPreferences _preferences;

  /// Counts recorded on [day], or an empty map if the stored data is older.
  Map<String, int> load(String day) {
    final source = _preferences.getString(_key);
    if (source == null) return {};

    final json = jsonDecode(source) as Map<String, Object?>;
    if (json['day'] != day) return {};
    return Map<String, int>.from(json['counts']! as Map<String, Object?>);
  }

  Future<void> save(String day, Map<String, int> counts) =>
      _preferences.setString(_key, jsonEncode({'day': day, 'counts': counts}));
}
