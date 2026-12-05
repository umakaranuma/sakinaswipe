import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/features/duas/data/dua_book_repository.dart';
import 'package:sakina_swipe/features/duas/domain/dua_chapter.dart';
import 'package:sakina_swipe/features/duas/domain/dua_credit.dart';

import '../../support/test_dependencies.dart';

void main() {
  final book = loadBundledDuaBook();
  final entries = [for (final chapter in book.chapters) ...chapter.entries];
  final recitations = [for (final entry in entries) ...entry.recitations];

  group('bundled Hisn al-Muslim', () {
    test('has every chapter and item, in order', () {
      expect(book.chapters, hasLength(132));
      expect(entries, hasLength(267));
      for (var n = 1; n <= book.chapters.length; n++) {
        expect(book.chapter(n).number, n);
      }
      expect(entries.map((entry) => entry.id).toSet(), hasLength(267));
      for (final entry in entries) {
        expect(
          entry.sections.expand((section) => section.blocks),
          isNotEmpty,
          reason: entry.id,
        );
      }
    });

    test('gives every dua all three layers, with no raw placeholders', () {
      expect(recitations, isNotEmpty);
      for (final dua in recitations) {
        for (final text in [dua.arabic, dua.transliteration, dua.translation]) {
          expect(text.trim(), isNotEmpty, reason: dua.id);
          expect(text, isNot(contains('{{')), reason: dua.id);
        }
        expect(dua.times, greaterThan(0), reason: dua.id);
      }
    });

    test('explains the gaps a reader has to fill', () {
      final withGaps = recitations.where((dua) => dua.blanks.isNotEmpty);

      expect(withGaps, isNotEmpty);
      for (final dua in withGaps) {
        expect(dua.arabic, contains('……'), reason: dua.id);
      }
    });

    test('only uses topics it declares, and every topic is used', () {
      final declared = {for (final topic in book.topics) topic.id};
      final used = {for (final chapter in book.chapters) ...chapter.topicIds};

      expect(used, declared);
    });

    test('carries the credit the app shows', () {
      final json =
          jsonDecode(File(AssetDuaBookRepository.assetPath).readAsStringSync())
              as Map<String, Object?>;

      expect(json['attribution'], duaBookAttribution);
    });
  });

  group('search', () {
    List<DuaChapter> find(String query, {String? topicId}) =>
        book.search(query, topicId: topicId);

    test('matches chapter numbers, titles and wording', () {
      expect(find(''), hasLength(132));
      expect(find('27').single.number, 27);
      expect(find('wake up'), isNotEmpty);
      expect(find('resurrection'), isNotEmpty);
      expect(find('zzzz'), isEmpty);
    });

    test('narrows to a topic', () {
      final travel = find('', topicId: 'travel');

      expect(travel, isNotEmpty);
      expect(travel.length, lessThan(132));
      expect(travel.every((c) => c.topicIds.contains('travel')), isTrue);
    });
  });

  test('a shared dua carries its source and licence', () {
    final chapter = book.chapter(1);
    final entry = chapter.entries.first;
    final passage = chapter.passageOf(entry.recitations.first, entry);

    expect(passage.heading, chapter.title);
    expect(passage.shareText, contains('Hisn al-Muslim ${entry.reference}'));
    expect(passage.shareText, contains('OpenDua, CC BY 4.0'));
  });
}
