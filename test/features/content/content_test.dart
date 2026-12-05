import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/content_catalog.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/feed/domain/feed_filter.dart';
import 'package:sakina_swipe/features/onboarding/domain/user_intent.dart';

import '../../support/test_dependencies.dart';

void main() {
  final catalog = loadBundledCatalog();

  group('bundled cards.json', () {
    test('parses, with cards for every routine and feed filter', () {
      for (final routine in RoutineKind.values) {
        expect(catalog.forRoutine(routine), isNotEmpty, reason: routine.name);
      }
      for (final filter in FeedFilter.values) {
        if (filter == FeedFilter.saved) continue;
        expect(filter.apply(catalog), isNotEmpty, reason: filter.name);
      }
    });

    test('orders every card of a routine that has a set sequence', () {
      for (final routine in RoutineKind.values) {
        if (routine.sequence.isEmpty) continue;
        expect(
          catalog.forRoutine(routine).map((card) => card.id),
          routine.sequence,
          reason: routine.name,
        );
      }
    });

    test('marks exactly the cards that the recitation manifest builds', () {
      final manifest =
          jsonDecode(File('tool/recitations.json').readAsStringSync())
              as Map<String, Object?>;
      final built = (manifest['clips']! as Map<String, Object?>).keys;

      expect(
        catalog.cards.where((card) => card.hasAudio).map((card) => card.id),
        unorderedEquals(built),
      );
    });
  });

  group('ContentCard.fromJson', () {
    final valid = <String, Object?>{
      'id': 'a',
      'type': 'dua',
      'title': 't',
      'arabic': 'ا',
      'translation': 'x',
      'reference': 'r',
    };

    test('applies defaults', () {
      final card = ContentCard.fromJson(valid);

      expect(card.repeatCount, 1);
      expect(card.routines, isEmpty);
      expect(card.moods, isEmpty);
      expect(card.hasRecitation, isFalse);
    });

    test('accepts a single routine name or a list', () {
      expect(ContentCard.fromJson({...valid, 'routine': 'morning'}).routines, {
        RoutineKind.morning,
      });
      expect(
        ContentCard.fromJson({
          ...valid,
          'routine': ['evening', 'sleep'],
        }).routines,
        {RoutineKind.evening, RoutineKind.sleep},
      );
    });

    for (final (field, value) in [
      ('type', 'poem'),
      ('moods', ['bored']),
      ('routine', 'noon'),
      ('repeat_count', 0),
      ('arabic', '  '),
      ('has_audio', 'yes'),
    ]) {
      test('rejects an invalid "$field"', () {
        expect(
          () => ContentCard.fromJson({...valid, field: value}),
          throwsFormatException,
        );
      });
    }

    test('catalog rejects duplicate ids', () {
      final card = ContentCard.fromJson(valid);

      expect(() => ContentCatalog([card, card]), throwsFormatException);
    });
  });

  group('FeedFilter', () {
    test('For You puts cards matching the intent first', () {
      final cards = FeedFilter.forYou.apply(
        catalog,
        intent: UserIntent.shortHadith,
      );

      expect(cards.first.type, ContentType.hadith);
      expect(cards, hasLength(catalog.cards.length));
    });

    test('Saved keeps bookmark order and ignores unknown ids', () {
      final ids = [catalog.cards[3].id, 'removed', catalog.cards[0].id];

      expect(FeedFilter.saved.apply(catalog, savedIds: ids), [
        catalog.cards[3],
        catalog.cards[0],
      ]);
    });
  });
}
