import 'dart:convert';

import 'package:sakina_swipe/features/prayers/domain/prayer.dart';
import 'package:sakina_swipe/features/prayers/domain/preset_prayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores the user's prayer times, and which prayers were prayed on one day.
class PrayerRepository {
  PrayerRepository(this._preferences);

  static const _prayersKey = 'prayers';
  static const _logKey = 'prayer_log';

  final SharedPreferences _preferences;

  /// Every preset, with the user's changes, followed by their own prayers.
  List<Prayer> load() {
    final source = _preferences.getString(_prayersKey);
    final saved = [
      if (source != null)
        for (final entry in jsonDecode(source) as List<Object?>)
          Prayer.fromJson(entry! as Map<String, Object?>),
    ];
    final byId = {
      for (final prayer in presetPrayers) prayer.id: prayer,
      for (final prayer in saved) prayer.id: prayer,
    };
    return byId.values.toList();
  }

  Future<void> save(List<Prayer> prayers) => _preferences.setString(
    _prayersKey,
    jsonEncode([for (final prayer in prayers) prayer.toJson()]),
  );

  /// Ids prayed on [day], or none if the stored log is older.
  Set<int> loadPrayed(String day) {
    final source = _preferences.getString(_logKey);
    if (source == null) return {};

    final json = jsonDecode(source) as Map<String, Object?>;
    if (json['day'] != day) return {};
    return Set<int>.from(json['ids']! as List<Object?>);
  }

  Future<void> savePrayed(String day, Set<int> ids) => _preferences.setString(
    _logKey,
    jsonEncode({'day': day, 'ids': ids.toList()}),
  );
}
