import 'package:shared_preferences/shared_preferences.dart';

class BookmarkRepository {
  BookmarkRepository(this._preferences);

  static const _key = 'bookmarks';

  final SharedPreferences _preferences;

  /// Saved card ids, most recently saved first.
  List<String> load() => _preferences.getStringList(_key) ?? const [];

  Future<void> save(List<String> cardIds) =>
      _preferences.setStringList(_key, cardIds);
}
