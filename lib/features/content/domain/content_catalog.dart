import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';

/// The read-only set of cards available to the app.
class ContentCatalog {
  ContentCatalog(List<ContentCard> cards)
    : cards = List.unmodifiable(cards),
      _byId = {for (final card in cards) card.id: card} {
    if (_byId.length != cards.length) {
      throw const FormatException('Card ids must be unique.');
    }
  }

  final List<ContentCard> cards;
  final Map<String, ContentCard> _byId;

  /// Cards for [ids], in the given order. Unknown ids are skipped.
  List<ContentCard> byIds(Iterable<String> ids) => [
    for (final id in ids) ?_byId[id],
  ];

  /// The cards of [routine], in the order they are recited.
  List<ContentCard> forRoutine(RoutineKind routine) {
    final members = [
      for (final card in cards)
        if (card.routines.contains(routine)) card,
    ];
    if (routine.sequence.isEmpty) return members;

    int placeOf(ContentCard card) => routine.sequence.indexOf(card.id);
    return members..sort((a, b) => placeOf(a).compareTo(placeOf(b)));
  }
}
