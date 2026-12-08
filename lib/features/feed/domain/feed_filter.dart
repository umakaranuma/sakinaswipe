import 'dart:math';

import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/content_catalog.dart';
import 'package:sakina_swipe/features/content/domain/mood.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/onboarding/domain/user_intent.dart';

/// The pills at the top of the feed.
enum FeedFilter {
  forYou('For You'),
  anxiety('Anxiety', moods: {Mood.anxiety, Mood.stress}),
  morningEvening('Morning/Evening'),
  quranDuas('Qur’an Duas'),
  protection('Protection', moods: {Mood.protection}),
  gratitude('Gratitude', moods: {Mood.gratitude}),
  forgiveness('Forgiveness', moods: {Mood.forgiveness}),
  prayer('Prayer', moods: {Mood.prayer}),
  sleep('Before Sleep', moods: {Mood.sleep}),
  family('Family & Home', moods: {Mood.family}),
  dailyLife('Daily Life', moods: {Mood.daily}),
  healing('Healing', moods: {Mood.healing}),
  travel('Travel', moods: {Mood.travel}),
  focus('Exam / Focus', moods: {Mood.focus}),
  saved('Saved');

  const FeedFilter(this.label, {this.moods = const {}});

  final String label;
  final Set<Mood> moods;

  /// The cards to swipe through for this filter, in display order. Given a
  /// [day], most filters are in a different order each day.
  List<ContentCard> apply(
    ContentCatalog catalog, {
    UserIntent? intent,
    List<String> savedIds = const [],
    DateTime? day,
  }) {
    return switch (this) {
      forYou => _prioritise(_shuffled(catalog.cards, day), intent),
      saved => catalog.byIds(savedIds),
      // Adhkar are recited in their order.
      morningEvening => [
        for (final card in catalog.cards)
          if (card.routines.contains(RoutineKind.morning) ||
              card.routines.contains(RoutineKind.evening))
            card,
      ],
      quranDuas => _shuffled([
        for (final card in catalog.cards)
          if (card.isFromQuran && card.type == ContentType.dua) card,
      ], day),
      _ => _shuffled([
        for (final card in catalog.cards)
          if (card.moods.any(moods.contains)) card,
      ], day),
    };
  }

  /// The same order all day, another one tomorrow.
  static List<ContentCard> _shuffled(List<ContentCard> cards, DateTime? day) {
    if (day == null) return cards;
    final date = DateTime.utc(day.year, day.month, day.day);
    final seed = date.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    return [...cards]..shuffle(Random(seed));
  }

  /// Moves cards that match the user's intent to the front, keeping the
  /// order within both groups.
  static List<ContentCard> _prioritise(
    List<ContentCard> cards,
    UserIntent? intent,
  ) {
    if (intent == null) return cards;
    return [
      ...cards.where(intent.matches),
      ...cards.where((card) => !intent.matches(card)),
    ];
  }
}
