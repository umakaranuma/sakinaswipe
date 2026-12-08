import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/content_catalog.dart';

/// Builds the catalogue from the card files, in the order given.
ContentCatalog parseCatalog(List<String> sources) => ContentCatalog([
  for (final source in sources)
    for (final entry in jsonDecode(source) as List<Object?>)
      ContentCard.fromJson(entry! as Map<String, Object?>),
]);

/// Source of the card library.
abstract interface class CardRepository {
  Future<ContentCatalog> loadCatalog();
}

/// Reads the library bundled with the app, so the feed works offline.
class AssetCardRepository implements CardRepository {
  AssetCardRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  /// The hand-written cards, then those built from the Quran and the dua book
  /// by `tool/build_cards.py`.
  static const assetPaths = [
    'assets/data/cards.json',
    'assets/data/library_cards.json',
  ];

  final AssetBundle _bundle;

  @override
  Future<ContentCatalog> loadCatalog() async => parseCatalog([
    for (final path in assetPaths) await _bundle.loadString(path),
  ]);
}
