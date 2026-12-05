import 'package:sakina_swipe/features/content/domain/content_card.dart';

/// Resolves where a card's recitation lives.
///
/// A card's own `audio_url` wins; otherwise a card marked `has_audio` is
/// expected at `<cdnBaseUrl>/audio/<card id>.mp3`.
class RecitationSource {
  const RecitationSource({required this.cdnBaseUrl});

  final String cdnBaseUrl;

  Uri? urlFor(ContentCard card) {
    if (card.audioUrl case final url?) return Uri.parse(url);
    if (!card.hasAudio || cdnBaseUrl.isEmpty) return null;

    final base = cdnBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    return Uri.parse('$base/audio/${card.id}.mp3');
  }
}
