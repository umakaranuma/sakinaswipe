import 'package:sakina_swipe/features/duas/domain/dua_chapter.dart';

/// A subject that chapters of the book can be filtered by.
class DuaTopic {
  const DuaTopic({required this.id, required this.label});

  final String id;
  final String label;
}

/// The whole of Hisn al-Muslim, chapter by chapter.
class DuaBook {
  DuaBook({required List<DuaTopic> topics, required List<DuaChapter> chapters})
    : topics = List.unmodifiable(topics),
      chapters = List.unmodifiable(chapters);

  final List<DuaTopic> topics;

  /// In order, so chapter `n` is at index `n - 1`.
  final List<DuaChapter> chapters;

  DuaChapter chapter(int number) => chapters[number - 1];

  /// Chapters about [topicId], if given, that match [query] by number, title
  /// or wording.
  List<DuaChapter> search(String query, {String? topicId}) {
    final text = query.trim().toLowerCase();
    final number = int.tryParse(text);

    bool matches(DuaChapter chapter) {
      if (topicId != null && !chapter.topicIds.contains(topicId)) return false;
      if (text.isEmpty) return true;
      return number != null
          ? chapter.number == number
          : chapter.searchText.contains(text);
    }

    return [...chapters.where(matches)];
  }
}
