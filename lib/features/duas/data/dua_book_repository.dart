import 'package:flutter/services.dart';
import 'package:sakina_swipe/core/utils/memoized.dart';
import 'package:sakina_swipe/features/duas/data/dua_book_parser.dart';
import 'package:sakina_swipe/features/duas/domain/dua_book.dart';

abstract interface class DuaBookRepository {
  Future<DuaBook> load();
}

/// Reads the book bundled with the app, the first time it is opened.
class AssetDuaBookRepository implements DuaBookRepository {
  AssetDuaBookRepository({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  static const assetPath = 'assets/duas/hisn_al_muslim.json';

  final AssetBundle _bundle;
  late final _book = Memoized(
    () async => parseDuaBook(await _bundle.loadString(assetPath, cache: false)),
  );

  @override
  Future<DuaBook> load() => _book();
}
