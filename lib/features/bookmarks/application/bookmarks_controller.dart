import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/bookmarks/data/bookmark_repository.dart';

class BookmarksController extends ChangeNotifier {
  BookmarksController(this._repository) : _ids = [..._repository.load()];

  final BookmarkRepository _repository;
  final List<String> _ids;

  /// Saved card ids, most recently saved first.
  List<String> get ids => List.unmodifiable(_ids);

  bool contains(String cardId) => _ids.contains(cardId);

  /// Takes over a list saved elsewhere, most recent first.
  Future<void> restore(List<String> cardIds) {
    _ids
      ..clear()
      ..addAll(cardIds);
    notifyListeners();
    return _repository.save(_ids);
  }

  /// Saves the card, or removes it if it was already saved.
  Future<void> toggle(String cardId) {
    if (!_ids.remove(cardId)) _ids.insert(0, cardId);
    notifyListeners();
    return _repository.save(_ids);
  }
}
