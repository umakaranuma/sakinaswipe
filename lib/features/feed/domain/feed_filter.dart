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
  gratitude('Gratitude', moods: {Mood.gratitude}),
  forgiveness('Forgiveness', moods: {Mood.forgiveness}),
  sleep('Before Sleep', moods: {Mood.sleep}),
  travel('Travel', moods: {Mood.travel}),
  focus('Exam / Focus', moods: {Mood.focus}),
  saved('Saved');

  const FeedFilter(this.label, {this.moods = const {}});

  final String label;
  final Set<Mood> moods;

  /// The cards to swipe through for this filter, in display order.
  List<ContentCard> apply(
    ContentCatalog catalog, {
    UserIntent? intent,
    List<String> savedIds = const [],
  }) {
    return switch (this) {
      forYou => _prioritise(catalog.cards, intent),
      saved => catalog.byIds(savedIds),
      morningEvening => [
        for (final card in catalog.cards)
          if (card.routines.contains(RoutineKind.morning) ||
              card.routines.contains(RoutineKind.evening))
            card,
      ],
      _ => [
        for (final card in catalog.cards)
          if (card.moods.any(moods.contains)) card,
      ],
    };
  }

  /// Moves cards that match the user's intent to the front, keeping the
  /// catalogue order within both groups.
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
