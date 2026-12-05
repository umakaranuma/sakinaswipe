import 'dart:convert';

import 'package:sakina_swipe/features/quran/domain/quran.dart';
import 'package:sakina_swipe/features/quran/domain/surah.dart';
import 'package:sakina_swipe/features/quran/domain/verse.dart';

/// Al-Fatiha opens with the basmala as a verse of its own.
const _alFatiha = 1;

/// At-Tawba is the one surah that is not opened with it.
const _atTawba = 9;

const _basmalaWords = 4;

/// Assembles the Quran from the three files in `assets/quran`.
///
/// Throws a [FormatException] if a verse is missing, so a damaged asset never
/// shows as a shorter surah.
Quran parseQuran({
  required String metadata,
  required String arabic,
  required String translation,
}) {
  final json = jsonDecode(metadata) as Map<String, Object?>;
  final surahs = [
    for (final entry in _objects(json['surahs']))
      Surah(
        number: entry['number']! as int,
        name: entry['name']! as String,
        arabicName: entry['arabicName']! as String,
        meaning: entry['meaning']! as String,
        verseCount: entry['verses']! as int,
        revelation: entry['revelation']! as String,
      ),
  ];

  final arabicLines = _readLines(arabic);
  final translationLines = _readLines(translation);
  final basmalas = <int, String>{};

  String lookUp(Map<VerseRef, String> lines, VerseRef ref) =>
      lines[ref] ?? (throw FormatException('Verse $ref is missing.'));

  Verse read(VerseRef ref) {
    var text = lookUp(arabicLines, ref);
    // The Arabic file writes the basmala in front of a surah's first verse.
    // It is shown above the surah instead; no character is altered.
    if (ref.verse == 1 && ref.surah != _alFatiha && ref.surah != _atTawba) {
      final words = text.split(' ');
      if (words.length <= _basmalaWords) {
        throw FormatException('Verse $ref should open with the basmala.');
      }
      basmalas[ref.surah] = words.take(_basmalaWords).join(' ');
      text = words.skip(_basmalaWords).join(' ');
    }
    return Verse(
      ref: ref,
      arabic: text,
      translation: lookUp(translationLines, ref),
    );
  }

  return Quran(
    surahs: surahs,
    verses: [
      for (final surah in surahs)
        [
          for (var verse = 1; verse <= surah.verseCount; verse++)
            read(VerseRef(surah.number, verse)),
        ],
    ],
    basmalas: basmalas,
    juzStarts: [
      for (final juz in _objects(json['juzs']))
        VerseRef(juz['surah']! as int, juz['verse']! as int),
    ],
  );
}

Iterable<Map<String, Object?>> _objects(Object? list) =>
    (list! as List<Object?>).cast<Map<String, Object?>>();

/// Reads `surah|verse|text` lines, skipping blanks and `#` comments.
Map<VerseRef, String> _readLines(String source) {
  final verses = <VerseRef, String>{};
  for (final line in const LineSplitter().convert(source)) {
    if (line.isEmpty || line.startsWith('#')) continue;
    final first = line.indexOf('|');
    final second = line.indexOf('|', first + 1);
    if (first < 0 || second < 0) {
      throw FormatException('Not a verse line: $line');
    }
    final ref = VerseRef(
      int.parse(line.substring(0, first)),
      int.parse(line.substring(first + 1, second)),
    );
    verses[ref] = line.substring(second + 1);
  }
  return verses;
}
