import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/content_catalog.dart';

/// Source of the card library.
abstract interface class CardRepository {
  Future<ContentCatalog> loadCatalog();
}

/// Reads the library bundled with the app, so the feed works offline.
class AssetCardRepository implements CardRepository {
  AssetCardRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const assetPath = 'assets/data/cards.json';

  final AssetBundle _bundle;

  @override
  Future<ContentCatalog> loadCatalog() async {
    final source = await _bundle.loadString(assetPath);
    final entries = jsonDecode(source) as List<Object?>;
    return ContentCatalog([
      for (final entry in entries)
        ContentCard.fromJson(entry! as Map<String, Object?>),
    ]);
  }
}
