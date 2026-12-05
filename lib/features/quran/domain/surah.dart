import 'package:flutter/foundation.dart';

@immutable
class Surah {
  const Surah({
    required this.number,
    required this.name,
    required this.arabicName,
    required this.meaning,
    required this.verseCount,
    required this.revelation,
  });

  final int number;

  /// Transliterated name, e.g. "Al-Baqara".
  final String name;
  final String arabicName;

  /// The name in English, e.g. "The Cow".
  final String meaning;
  final int verseCount;

  /// "Meccan" or "Medinan".
  final String revelation;

  String get summary => '$meaning · $verseCount verses';
}
