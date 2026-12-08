import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/content/domain/layered_text.dart';
import 'package:sakina_swipe/features/content/domain/mood.dart';
import 'package:sakina_swipe/features/content/domain/passage.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';

enum ContentType {
  dua('Dua'),
  adhkar('Adhkar'),
  hadith('Hadith');

  const ContentType(this.label);

  final String label;
}

/// One swipeable remembrance: a Dua, an Adhkar entry or a short Hadith.
@immutable
class ContentCard implements LayeredText {
  const ContentCard({
    required this.id,
    required this.type,
    required this.title,
    required this.arabic,
    required this.translation,
    required this.reference,
    this.credit,
    this.transliteration,
    this.moods = const [],
    this.routines = const {},
    this.repeatCount = 1,
    this.hasAudio = false,
    this.audioUrl,
  });

  /// Parses one entry of a card file.
  ///
  /// Throws a [FormatException] naming the card and field when the entry does
  /// not satisfy the schema, so bad content fails loudly in tests.
  factory ContentCard.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) {
      throw FormatException('Card is missing a string "id": $json');
    }

    Never invalid(String field) =>
        throw FormatException('Card "$id" has an invalid "$field".');

    String requireText(String field) {
      final value = json[field];
      return value is String && value.trim().isNotEmpty
          ? value
          : invalid(field);
    }

    T parseName<T extends Enum>(List<T> values, Object? name, String field) =>
        values.asNameMap()[name] ?? invalid(field);

    final moods = json['moods'] ?? const <Object?>[];
    if (moods is! List<Object?>) invalid('moods');

    // "routine" accepts a single name or a list; "anytime" means none.
    final routine = json['routine'] ?? 'anytime';
    final routineNames = routine is List<Object?> ? routine : [routine];

    final repeatCount = json['repeat_count'] ?? 1;
    if (repeatCount is! int || repeatCount < 1) invalid('repeat_count');

    final hasAudio = json['has_audio'] ?? false;
    if (hasAudio is! bool) invalid('has_audio');

    return ContentCard(
      id: id,
      type: parseName(ContentType.values, json['type'], 'type'),
      title: requireText('title'),
      arabic: requireText('arabic'),
      translation: requireText('translation'),
      reference: requireText('reference'),
      credit: json['credit'] as String?,
      transliteration: json['transliteration'] as String?,
      moods: [for (final name in moods) parseName(Mood.values, name, 'moods')],
      routines: {
        for (final name in routineNames)
          if (name != 'anytime') parseName(RoutineKind.values, name, 'routine'),
      },
      repeatCount: repeatCount,
      hasAudio: hasAudio,
      audioUrl: json['audio_url'] as String?,
    );
  }

  final String id;
  final ContentType type;
  final String title;

  @override
  final String arabic;

  @override
  final String? transliteration;

  @override
  final String translation;

  final String reference;

  /// Who must be named wherever the text is taken out of the app.
  final String? credit;
  final List<Mood> moods;
  final Set<RoutineKind> routines;
  final int repeatCount;

  /// Whether a recording of this card has been published to the audio CDN.
  final bool hasAudio;

  /// Full URL of a recording hosted somewhere other than the audio CDN.
  final String? audioUrl;

  /// The reference with the credit that travels with it.
  String get citation => [reference, ?credit].join(' · ');

  bool get isFromQuran => reference.startsWith('Quran ');

  /// Whether there is anything to listen to.
  bool get hasRecitation => hasAudio || audioUrl != null;

  /// Whether the card calls for more than one recitation.
  bool get isRepeated => repeatCount > 1;

  /// Short heading shown on the card, e.g. "Morning Adhkar · Anxiety".
  String categoryLabel([RoutineKind? routine]) {
    final lead = routine?.title ?? type.label;
    return moods.isEmpty ? lead : '$lead · ${moods.first.label}';
  }

  /// The card as something to copy or share, labelled [heading].
  Passage toPassage({String? heading}) => Passage(
    id: id,
    heading: heading ?? type.label,
    arabic: arabic,
    transliteration: transliteration,
    translation: translation,
    reference: citation,
  );

  @override
  bool operator ==(Object other) => other is ContentCard && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
