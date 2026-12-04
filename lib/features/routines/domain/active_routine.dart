import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';

/// The routine a recitation of [card] counts towards at time [now], when it is
/// read outside a specific routine (for example in the main feed).
///
/// Returns `null` for cards that belong to no routine.
RoutineKind? activeRoutineFor(ContentCard card, DateTime now) {
  if (card.routines.isEmpty) return null;

  // Most fitting first; late at night evening still beats next morning.
  final preferred = switch (now.hour) {
    >= 21 || < 4 => const [RoutineKind.sleep, RoutineKind.evening],
    < 12 => const [RoutineKind.morning],
    _ => const [RoutineKind.evening],
  };
  return preferred.where(card.routines.contains).firstOrNull ??
      card.routines.first;
}
