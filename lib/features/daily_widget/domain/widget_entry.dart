import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/content/domain/content_catalog.dart';

/// A text short enough to show whole on the home screen.
@immutable
class WidgetEntry {
  const WidgetEntry({
    required this.arabic,
    required this.translation,
    required this.reference,
  });

  static const maxArabicLength = 140;
  static const maxTranslationLength = 140;

  final String arabic;
  final String translation;
  final String reference;

  Map<String, String> toJson() => {
    'arabic': arabic,
    'translation': translation,
    'reference': reference,
  };
}

/// The cards the widget rotates through. Longer ones are left out rather than
/// cut off, so no text is ever shown in part.
List<WidgetEntry> widgetEntries(ContentCatalog catalog) => [
  for (final card in catalog.cards)
    if (card.arabic.length <= WidgetEntry.maxArabicLength &&
        card.translation.length <= WidgetEntry.maxTranslationLength)
      WidgetEntry(
        arabic: card.arabic,
        translation: card.translation,
        reference: card.reference,
      ),
];
