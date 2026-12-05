import 'package:flutter/services.dart';
import 'package:sakina_swipe/core/utils/memoized.dart';
import 'package:sakina_swipe/features/quran/data/quran_parser.dart';
import 'package:sakina_swipe/features/quran/domain/quran.dart';

abstract interface class QuranRepository {
  Future<Quran> load();
}

/// Reads the Quran bundled with the app, so it works offline. It is parsed the
/// first time someone opens it, not at start-up.
class AssetQuranRepository implements QuranRepository {
  AssetQuranRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const metadataPath = 'assets/quran/metadata.json';
  static const arabicPath = 'assets/quran/quran-uthmani.txt';
  static const translationPath = 'assets/quran/en-pickthall.txt';

  final AssetBundle _bundle;
  late final _quran = Memoized(_read);

  @override
  Future<Quran> load() => _quran();

  Future<Quran> _read() async {
    Future<String> asset(String path) => _bundle.loadString(path, cache: false);
    final (metadata, arabic, translation) = await (
      asset(metadataPath),
      asset(arabicPath),
      asset(translationPath),
    ).wait;
    return parseQuran(
      metadata: metadata,
      arabic: arabic,
      translation: translation,
    );
  }
}
