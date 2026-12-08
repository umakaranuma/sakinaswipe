import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/feed/domain/feed_filter.dart';
import 'package:sakina_swipe/features/quran/domain/verse.dart';
import 'package:sakina_swipe/features/tasbih/domain/tasbih_phrase.dart';

import '../../support/test_dependencies.dart';

void main() {
  final catalog = loadBundledCatalog();
  Iterable<ContentCard> cardsStarting(String prefix) =>
      catalog.cards.where((card) => card.id.startsWith(prefix));

  group('cards built from the library', () {
    test('Quran cards hold their verses exactly as bundled', () {
      final quran = loadBundledQuran();
      final cards = cardsStarting('q_').toList();
      expect(cards, hasLength(greaterThanOrEqualTo(40)));

      for (final card in cards) {
        final parts = RegExp(
          r'^Quran (\d+):(\d+)(?:-(\d+))?$',
        ).firstMatch(card.reference)!;
        final first = int.parse(parts[2]!);
        final last = int.parse(parts[3] ?? parts[2]!);
        final List<Verse> verses = quran
            .versesOf(int.parse(parts[1]!))
            .sublist(first - 1, last);

        expect(
          card.arabic,
          verses.map((verse) => verse.arabic).join(' ۝ '),
          reason: card.reference,
        );
        expect(
          card.translation,
          verses.map((verse) => verse.translation).join(' '),
          reason: card.reference,
        );
      }
    });

    test('dua book cards hold their item exactly as bundled', () {
      final recitations = {
        for (final chapter in loadBundledDuaBook().chapters)
          for (final entry in chapter.entries)
            'hisn_${entry.reference}': entry.recitations,
      };
      final cards = cardsStarting('hisn_').toList();
      expect(cards, hasLength(greaterThan(100)));

      for (final card in cards) {
        final recitation = recitations[card.id]!.single;
        expect(card.arabic, recitation.arabic, reason: card.id);
        expect(card.translation, recitation.translation, reason: card.id);
        expect(
          card.transliteration,
          recitation.transliteration,
          reason: card.id,
        );
        expect(card.repeatCount, recitation.times, reason: card.id);
      }
    });

    test('carry their credit wherever they are shared', () {
      for (final card in [...cardsStarting('q_'), ...cardsStarting('hisn_')]) {
        expect(card.credit, isNotNull, reason: card.id);
        expect(card.toPassage().reference, card.citation, reason: card.id);
      }
    });
  });

  group('hand-written cards', () {
    // Their English has no licensed source yet. The Hadith need a translator;
    // the dua book's translation of the other one leaves a word out.
    bool isAwaitingSource(ContentCard card) =>
        card.type == ContentType.hadith || card.id == 'dua_distress';

    test('quote a licensed translation, and credit it', () {
      final quran = loadBundledQuran();
      final verses = [
        for (final surah in quran.surahs)
          quran.versesOf(surah.number).map((v) => v.translation).join(' '),
      ];
      final book = {
        for (final chapter in loadBundledDuaBook().chapters)
          for (final entry in chapter.entries)
            for (final recitation in entry.recitations) recitation.translation,
      };

      for (final card in catalog.cards) {
        if (isAwaitingSource(card)) continue;
        expect(card.credit, isNotNull, reason: card.id);
        expect(
          book.contains(card.translation) ||
              verses.any((surah) => surah.contains(card.translation)),
          isTrue,
          reason: card.id,
        );
      }
    });
  });

  group('the daily order', () {
    List<String> idsOn(DateTime day, {FeedFilter filter = FeedFilter.forYou}) =>
        [for (final card in filter.apply(catalog, day: day)) card.id];

    test('stays the same all day and changes the next', () {
      final morning = idsOn(DateTime(2026, 1, 15, 6));

      expect(idsOn(DateTime(2026, 1, 15, 23)), morning);
      expect(idsOn(DateTime(2026, 1, 16)), isNot(morning));
      expect(idsOn(DateTime(2026, 1, 16)), unorderedEquals(morning));
    });

    test('leaves the morning and evening adhkar in order', () {
      expect(
        idsOn(DateTime(2026, 1, 15), filter: FeedFilter.morningEvening),
        idsOn(DateTime(2026, 1, 16), filter: FeedFilter.morningEvening),
      );
    });
  });

  test('every tasbih phrase has its card', () {
    for (final phrase in TasbihPhrase.values) {
      expect(catalog.byIds([phrase.cardId]), hasLength(1), reason: phrase.name);
    }
  });
}
