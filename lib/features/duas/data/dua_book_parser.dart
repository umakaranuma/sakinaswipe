import 'dart:convert';

import 'package:sakina_swipe/features/duas/domain/dua_book.dart';
import 'package:sakina_swipe/features/duas/domain/dua_chapter.dart';

typedef _Json = Map<String, Object?>;

/// A named gap in a text, such as `{{deceasedName}}`.
final _blank = RegExp(r'\{\{\w+\}\}');

/// How a gap is shown to the reader.
const _gap = '……';

/// Reads `assets/duas/hisn_al_muslim.json`.
DuaBook parseDuaBook(String source) {
  final json = jsonDecode(source) as _Json;
  return DuaBook(
    topics: [
      for (final topic in _objects(json['topics']))
        DuaTopic(id: topic['id']! as String, label: topic['label']! as String),
    ],
    chapters: [
      for (final chapter in _objects(json['chapters'])) _chapter(chapter),
    ],
  );
}

Iterable<_Json> _objects(Object? list) =>
    (list as List<Object?>? ?? const []).cast<_Json>();

DuaChapter _chapter(_Json json) => DuaChapter(
  number: json['number']! as int,
  title: json['title']! as String,
  topicIds: {...(json['topics']! as List<Object?>).cast<String>()},
  entries: [for (final entry in _objects(json['entries'])) _entry(entry)],
);

DuaEntry _entry(_Json json) => DuaEntry(
  id: json['id']! as String,
  reference: json['reference']! as String,
  sections: [
    for (final section in _objects(json['sections']))
      DuaSection(
        label: section['label'] as String?,
        condition: section['condition'] as String?,
        blocks: _blocks(section['blocks']),
      ),
  ],
);

List<DuaBlock> _blocks(Object? list) => [
  for (final block in _objects(list)) _block(block),
];

DuaBlock _block(_Json json) => switch (json['type']) {
  'recitation' => DuaRecitation(
    id: json['id']! as String,
    arabic: _fill(json['arabic']),
    transliteration: _fill(json['transliteration']),
    translation: _fill(json['translation']),
    times: json['times'] as int? ?? 1,
    speaker: json['speaker'] as String?,
    blanks: [
      for (final blank in _objects(json['blanks']))
        blank['instruction']! as String,
    ],
  ),
  'narration' || 'instruction' => DuaNote(
    text: json['text']! as String,
    arabic: json['arabic'] as String?,
  ),
  'repeat' => DuaRepeat(
    times: json['times']! as int,
    blocks: _blocks(json['blocks']),
  ),
  final type => throw FormatException('Unknown dua block "$type".'),
};

String _fill(Object? text) => (text! as String).replaceAll(_blank, _gap);
