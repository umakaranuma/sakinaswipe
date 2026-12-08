import 'dart:convert';

import 'package:sakina_swipe/features/sync/domain/sync_row.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers whose data is on this device, and how each table looked when the
/// device and the account last agreed.
class SyncLedger {
  SyncLedger(this._preferences);

  static const _prefix = 'sync_';
  static const _ownerKey = '${_prefix}owner';
  static const _timeKey = '${_prefix}at';

  final SharedPreferences _preferences;

  String? get owner => _preferences.getString(_ownerKey);

  Future<void> setOwner(String userId) =>
      _preferences.setString(_ownerKey, userId);

  DateTime? get lastSyncedAt =>
      DateTime.tryParse(_preferences.getString(_timeKey) ?? '');

  Future<void> markSynced(DateTime time) =>
      _preferences.setString(_timeKey, time.toIso8601String());

  /// `null` when [table] has never been synced.
  List<SyncRow>? baseOf(String table) {
    final source = _preferences.getString(_baseKey(table));
    if (source == null) return null;
    return [
      for (final row in jsonDecode(source) as List<Object?>)
        row! as Map<String, Object?>,
    ];
  }

  Future<void> saveBase(String table, List<SyncRow> rows) =>
      _preferences.setString(_baseKey(table), jsonEncode(rows));

  Future<void> forgetBase(String table) => _preferences.remove(_baseKey(table));

  Future<void> clear() async {
    for (final key in _preferences.getKeys().toList()) {
      if (key.startsWith(_prefix)) await _preferences.remove(key);
    }
  }

  static String _baseKey(String table) => '${_prefix}base_$table';
}
