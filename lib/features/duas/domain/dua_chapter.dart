import 'package:sakina_swipe/features/content/domain/layered_text.dart';
import 'package:sakina_swipe/features/content/domain/passage.dart';

class DuaChapter {
  DuaChapter({
    required this.number,
    required this.title,
    required this.topicIds,
    required this.entries,
  });

  final int number;
  final String title;
  final Set<String> topicIds;
  final List<DuaEntry> entries;

  /// Everything a search can match, lower-cased.
  late final String searchText = [
    title,
    for (final entry in entries)
      for (final recitation in entry.recitations) ...[
        recitation.translation,
        recitation.transliteration,
      ],
  ].join('\n').toLowerCase();

  /// A dua of this chapter as something to copy or share. The reference
  /// carries the credit the translation's licence asks for.
  Passage passageOf(DuaRecitation recitation, DuaEntry entry) => Passage(
    id: recitation.id,
    heading: title,
    arabic: recitation.arabic,
    transliteration: recitation.transliteration,
    translation: recitation.translation,
    reference: 'Hisn al-Muslim ${entry.reference} · OpenDua, CC BY 4.0',
  );
}

/// One numbered item of the book.
class DuaEntry {
  const DuaEntry({
    required this.id,
    required this.reference,
    required this.sections,
  });

  final String id;

  /// The item's number in Hisn al-Muslim.
  final String reference;

  /// Usually one; several where the wording depends on the occasion.
  final List<DuaSection> sections;

  Iterable<DuaRecitation> get recitations =>
      sections.expand((section) => _recitationsIn(section.blocks));

  static Iterable<DuaRecitation> _recitationsIn(List<DuaBlock> blocks) =>
      blocks.expand(
        (block) => switch (block) {
          DuaRecitation() => [block],
          DuaRepeat() => _recitationsIn(block.blocks),
          DuaNote() => const <DuaRecitation>[],
        },
      );
}

class DuaSection {
  const DuaSection({required this.blocks, this.label, this.condition});

  /// Names this wording among its alternatives, e.g. "Morning".
  final String? label;

  /// When to use it, e.g. "In the morning".
  final String? condition;
  final List<DuaBlock> blocks;
}

/// One piece of an item, in the order it is read.
sealed class DuaBlock {
  const DuaBlock();
}

/// Words to be recited.
final class DuaRecitation extends DuaBlock implements LayeredText {
  const DuaRecitation({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    this.times = 1,
    this.speaker,
    this.blanks = const [],
  });

  final String id;

  @override
  final String arabic;

  @override
  final String transliteration;

  @override
  final String translation;

  /// How often it is said.
  final int times;

  /// Who says it, where an exchange has several voices.
  final String? speaker;

  /// What to say in each gap the text leaves open.
  final List<String> blanks;
}

/// A report or a direction that frames the words to recite.
final class DuaNote extends DuaBlock {
  const DuaNote({required this.text, this.arabic});

  final String text;
  final String? arabic;
}

/// A run of blocks that is gone through several times.
final class DuaRepeat extends DuaBlock {
  const DuaRepeat({required this.times, required this.blocks});

  final int times;
  final List<DuaBlock> blocks;
}
