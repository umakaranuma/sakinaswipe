import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/quran/data/reading_position_repository.dart';
import 'package:sakina_swipe/features/quran/domain/verse.dart';

/// Remembers where the user stopped reading the Quran.
class ReadingPositionController extends ChangeNotifier {
  ReadingPositionController(this._repository) : _lastRead = _repository.load();

  final ReadingPositionRepository _repository;
  VerseRef? _lastRead;

  VerseRef? get lastRead => _lastRead;

  /// Takes over a position saved elsewhere; `null` forgets it.
  Future<void> restore(VerseRef? ref) {
    _lastRead = ref;
    notifyListeners();
    return ref == null ? _repository.clear() : _repository.save(ref);
  }

  Future<void> markRead(VerseRef ref) {
    if (ref == _lastRead) return Future.value();
    _lastRead = ref;
    notifyListeners();
    return _repository.save(ref);
  }
}
