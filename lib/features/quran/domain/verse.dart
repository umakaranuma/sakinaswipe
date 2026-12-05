import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/content/domain/layered_text.dart';
import 'package:sakina_swipe/features/content/domain/passage.dart';
import 'package:sakina_swipe/features/quran/domain/surah.dart';

/// Points at one verse, written "2:255".
@immutable
class VerseRef {
  const VerseRef(this.surah, this.verse);

  /// Reads "2:255" or "2.255"; null for anything else.
  static VerseRef? tryParse(String text) {
    final match = _pattern.firstMatch(text);
    return match == null
        ? null
        : VerseRef(int.parse(match[1]!), int.parse(match[2]!));
  }

  static final _pattern = RegExp(r'^\s*(\d{1,3})\s*[:.]\s*(\d{1,3})\s*$');

  final int surah;
  final int verse;

  @override
  String toString() => '$surah:$verse';

  @override
  bool operator ==(Object other) =>
      other is VerseRef && other.surah == surah && other.verse == verse;

  @override
  int get hashCode => Object.hash(surah, verse);
}

@immutable
class Verse implements LayeredText {
  const Verse({
    required this.ref,
    required this.arabic,
    required this.translation,
  });

  final VerseRef ref;

  @override
  final String arabic;

  @override
  final String translation;

  @override
  String? get transliteration => null;

  /// The verse as something to copy or share.
  Passage toPassage(Surah surah) => Passage(
    id: 'quran_${ref.surah}_${ref.verse}',
    heading: surah.name,
    arabic: arabic,
    translation: translation,
    reference: 'Quran $ref · Tanzil.net · tr. Pickthall',
  );
}
