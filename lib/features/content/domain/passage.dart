import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/content/domain/layered_text.dart';

/// A self-contained excerpt that can be copied or shared: a card, a verse or a
/// dua from the book.
@immutable
class Passage implements LayeredText {
  const Passage({
    required this.id,
    required this.heading,
    required this.arabic,
    required this.translation,
    required this.reference,
    this.transliteration,
  });

  /// Stable and safe to use in file names.
  final String id;

  /// Short label saying what this is, e.g. "Evening Adhkar" or "Al-Baqara".
  final String heading;

  @override
  final String arabic;

  @override
  final String? transliteration;

  @override
  final String translation;

  /// Where the text comes from, including any credit that must travel with it.
  final String reference;

  /// Plain-text form used for copying and sharing.
  String get shareText => '$arabic\n\n$translation\n\n— $reference';
}
