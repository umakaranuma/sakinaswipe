import 'dart:convert';

import 'package:sakina_swipe/features/settings/domain/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  SettingsRepository(this._preferences);

  static const _key = 'settings';

  final SharedPreferences _preferences;

  AppSettings load() {
    final source = _preferences.getString(_key);
    if (source == null) return const AppSettings();
    return AppSettings.fromJson(jsonDecode(source) as Map<String, Object?>);
  }

  Future<void> save(AppSettings settings) =>
      _preferences.setString(_key, jsonEncode(settings.toJson()));
}
