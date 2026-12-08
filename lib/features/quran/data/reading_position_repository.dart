import 'package:sakina_swipe/features/quran/domain/verse.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReadingPositionRepository {
  ReadingPositionRepository(this._preferences);

  static const _key = 'quran_last_read';

  final SharedPreferences _preferences;

  VerseRef? load() => VerseRef.tryParse(_preferences.getString(_key) ?? '');

  Future<void> save(VerseRef ref) => _preferences.setString(_key, '$ref');

  Future<void> clear() => _preferences.remove(_key);
}
