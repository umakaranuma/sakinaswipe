import 'package:sakina_swipe/features/quran/domain/surah.dart';
import 'package:sakina_swipe/features/quran/domain/verse.dart';

/// The whole Quran: its surahs, verses and thirty juz.
class Quran {
  Quran({
    required List<Surah> surahs,
    required this._verses,
    required this._basmalas,
    required List<VerseRef> juzStarts,
  }) : surahs = List.unmodifiable(surahs),
       juzStarts = List.unmodifiable(juzStarts);

  /// In order, so surah `n` is at index `n - 1`.
  final List<Surah> surahs;

  /// Where each juz begins, juz `n` at index `n - 1`.
  final List<VerseRef> juzStarts;

  final List<List<Verse>> _verses;
  final Map<int, String> _basmalas;

  Surah surah(int number) => surahs[number - 1];

  List<Verse> versesOf(int surah) => _verses[surah - 1];

  /// The opening basmala printed above a surah. Null for Al-Fatiha, where it
  /// is the first verse, and for At-Tawba, which has none.
  String? basmalaOf(int surah) => _basmalas[surah];

  bool contains(VerseRef ref) =>
      ref.surah >= 1 &&
      ref.surah <= surahs.length &&
      ref.verse >= 1 &&
      ref.verse <= surah(ref.surah).verseCount;

  /// Surahs whose number, name or meaning matches [query].
  List<Surah> search(String query) {
    final text = query.trim();
    if (text.isEmpty) return surahs;

    final number = int.tryParse(text);
    if (number != null) {
      return [...surahs.where((surah) => surah.number == number)];
    }

    final key = _searchKey(text);
    bool matches(Surah surah) =>
        surah.arabicName.contains(text) ||
        (key.isNotEmpty &&
            (_searchKey(surah.name).contains(key) ||
                _searchKey(surah.meaning).contains(key)));
    return [...surahs.where(matches)];
  }

  /// Ignores punctuation, long vowels and a final "h", so that "fatihah" finds
  /// "Al-Faatiha".
  static String _searchKey(String text) => text
      .toLowerCase()
      .replaceAll(RegExp('[^a-z]'), '')
      .replaceAllMapped(RegExp(r'([aeiou])\1+'), (match) => match[1]!)
      .replaceFirst(RegExp(r'h$'), '');
}
