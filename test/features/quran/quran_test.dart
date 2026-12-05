import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/features/quran/application/reading_position_controller.dart';
import 'package:sakina_swipe/features/quran/data/quran_parser.dart';
import 'package:sakina_swipe/features/quran/data/quran_repository.dart';
import 'package:sakina_swipe/features/quran/data/reading_position_repository.dart';
import 'package:sakina_swipe/features/quran/domain/verse.dart';

import '../../support/test_dependencies.dart';

void main() {
  final quran = loadBundledQuran();

  String asset(String path) => File(path).readAsStringSync();

  group('bundled Quran', () {
    test('has every surah and verse, each in both languages', () {
      expect(quran.surahs, hasLength(114));
      var total = 0;
      for (final surah in quran.surahs) {
        final verses = quran.versesOf(surah.number);
        expect(verses, hasLength(surah.verseCount), reason: surah.name);
        for (final verse in verses) {
          expect(verse.arabic.trim(), isNotEmpty, reason: '${verse.ref}');
          expect(verse.translation.trim(), isNotEmpty, reason: '${verse.ref}');
        }
        total += verses.length;
      }
      expect(total, 6236);
    });

    test('shows the Arabic exactly as Tanzil wrote it', () {
      final lines = asset(AssetQuranRepository.arabicPath).split('\n').toSet();

      for (final surah in quran.surahs) {
        for (final verse in quran.versesOf(surah.number)) {
          final basmala = verse.ref.verse == 1
              ? quran.basmalaOf(surah.number)
              : null;
          final text = [?basmala, verse.arabic].join(' ');
          final line = '${surah.number}|${verse.ref.verse}|$text';
          expect(lines, contains(line));
        }
      }
    });

    test('keeps the notices the licences require', () {
      final arabic = asset(AssetQuranRepository.arabicPath);
      expect(arabic, contains('Copyright (C) 2007-2026 Tanzil Project'));
      expect(arabic, contains('CHANGING IT IS NOT ALLOWED'));

      final translation = asset(AssetQuranRepository.translationPath);
      expect(translation.toLowerCase(), isNot(contains('gutenberg')));
    });

    test('prints the basmala above every surah but the first and ninth', () {
      expect(quran.basmalaOf(1), isNull);
      expect(quran.basmalaOf(9), isNull);
      expect([
        for (var n = 1; n <= 114; n++) ?quran.basmalaOf(n),
      ], hasLength(112));
    });

    test('has the verses whose markers are mistyped in the source', () {
      String translationOf(int surah, int verse) =>
          quran.versesOf(surah)[verse - 1].translation;

      expect(translationOf(17, 33), startsWith('And slay not the life'));
      expect(translationOf(39, 46), startsWith('Say: O Allah!'));
      expect(translationOf(45, 32), startsWith('And when it was said'));
      expect(translationOf(56, 26), startsWith('(Naught) but the saying'));
    });

    test('divides into thirty juz, in order', () {
      expect(quran.juzStarts, hasLength(30));
      expect(quran.juzStarts.first, const VerseRef(1, 1));
      expect(quran.juzStarts.every(quran.contains), isTrue);
      final positions = [
        for (final start in quran.juzStarts) start.surah * 1000 + start.verse,
      ];
      expect(positions, orderedEquals([...positions]..sort()));
    });

    test('refuses a file with a verse missing', () {
      final cut = asset(
        AssetQuranRepository.translationPath,
      ).replaceFirst(RegExp(r'^2\|255\|.*\n', multiLine: true), '');

      expect(
        () => parseQuran(
          metadata: asset(AssetQuranRepository.metadataPath),
          arabic: asset(AssetQuranRepository.arabicPath),
          translation: cut,
        ),
        throwsFormatException,
      );
    });
  });

  group('search', () {
    Iterable<int> numbers(String query) =>
        quran.search(query).map((surah) => surah.number);

    test('finds surahs by name, meaning, number or Arabic name', () {
      expect(numbers('fatihah'), contains(1));
      expect(numbers('Baqarah'), contains(2));
      expect(numbers('the cow'), contains(2));
      expect(numbers('36'), [36]);
      expect(numbers(quran.surah(112).arabicName), [112]);
      expect(numbers(''), hasLength(114));
      expect(numbers('zzzz'), isEmpty);
      expect(numbers('!'), isEmpty);
    });

    test('reads verse references', () {
      expect(VerseRef.tryParse(' 2:255 '), const VerseRef(2, 255));
      expect(VerseRef.tryParse('2.255'), const VerseRef(2, 255));
      expect(VerseRef.tryParse('255'), isNull);
      expect(quran.contains(const VerseRef(2, 287)), isFalse);
      expect(quran.contains(const VerseRef(115, 1)), isFalse);
    });
  });

  test('the reading position survives a restart', () async {
    final preferences = await emptyPreferences();
    ReadingPositionController open() =>
        ReadingPositionController(ReadingPositionRepository(preferences));

    final first = open();
    expect(first.lastRead, isNull);
    await first.markRead(const VerseRef(18, 10));

    expect(open().lastRead, const VerseRef(18, 10));
  });
}
