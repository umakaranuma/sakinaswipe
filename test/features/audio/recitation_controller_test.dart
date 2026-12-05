import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/audio/data/recitation_cache.dart';
import 'package:sakina_swipe/features/audio/domain/recitation_source.dart';

import '../../support/fakes.dart';
import '../../support/test_dependencies.dart';

void main() {
  final catalog = loadBundledCatalog();
  final first = catalog.cards[0];
  final second = catalog.cards[1];

  late FakeRecitationPlayer player;
  late FakeRecitationCache cache;
  late RecitationController audio;

  RecitationController controller({String cdn = 'https://cdn.test/'}) =>
      RecitationController(
        player: player,
        cache: cache,
        source: RecitationSource(cdnBaseUrl: cdn),
      );

  Uri urlOf(String id) => Uri.parse('https://cdn.test/audio/$id.mp3');

  setUp(() {
    player = FakeRecitationPlayer();
    cache = FakeRecitationCache();
    audio = controller();
  });

  test('is unavailable while no CDN is configured', () async {
    expect(await controller(cdn: '').toggle(first), PlayResult.unavailable);
  });

  test('is unavailable for a card without a recording', () async {
    final silent = catalog.cards.firstWhere((card) => !card.hasRecitation);

    expect(await audio.toggle(silent), PlayResult.unavailable);
    expect(player.log, isNot(contains('play')));
  });

  test('plays the file stored under the card id, then pauses', () async {
    await audio.toggle(first);
    expect(audio.statusOf(first), PlaybackStatus.playing);
    expect(audio.remainingOf(first), const Duration(seconds: 18));

    await audio.toggle(first);

    expect(audio.statusOf(first), PlaybackStatus.paused);
    expect(player.log, [
      'stop',
      'open /cache/audio/${first.id}.mp3',
      'play',
      'pause',
    ]);
  });

  test('returns to idle when playback completes', () async {
    await audio.toggle(first);

    player.completion.add(null);

    expect(audio.statusOf(first), PlaybackStatus.idle);
  });

  test('follows pauses and resumes made by the system', () async {
    await audio.toggle(first);

    player.playing.add(false);
    expect(audio.statusOf(first), PlaybackStatus.paused);

    player.playing.add(true);
    expect(audio.statusOf(first), PlaybackStatus.playing);
  });

  test('a slow download never replaces a newer request', () async {
    cache.pending = {};
    final slow = audio.toggle(first);
    await pumpEventQueue();
    final latest = audio.toggle(second);
    await pumpEventQueue();

    cache.pending![urlOf(second.id)]!.complete('second.mp3');
    await latest;
    cache.pending![urlOf(first.id)]!.complete('first.mp3');
    await slow;

    expect(audio.statusOf(second), PlaybackStatus.playing);
    expect(player.log, isNot(contains('open first.mp3')));
  });

  test('toggling while loading cancels', () async {
    cache.pending = {};
    final loading = audio.toggle(first);
    await pumpEventQueue();

    await audio.toggle(first);
    cache.pending![urlOf(first.id)]!.complete('first.mp3');
    await loading;

    expect(audio.statusOf(first), PlaybackStatus.idle);
    expect(player.log, isNot(contains('play')));
  });

  test('a file missing on the server is reported as unavailable', () async {
    cache.fetchError = RecitationNotFoundException(urlOf(first.id));

    expect(await audio.toggle(first), PlayResult.unavailable);
    expect(audio.statusOf(first), PlaybackStatus.idle);
  });

  test('a network failure is reported and leaves it idle', () async {
    cache.fetchError = Exception('offline');

    expect(await audio.toggle(first), PlayResult.failed);
    expect(audio.statusOf(first), PlaybackStatus.idle);
  });

  test('an unplayable file is removed from the cache', () async {
    player.openError = Exception('corrupt');

    expect(await audio.toggle(first), PlayResult.failed);
    expect(cache.evicted, [urlOf(first.id)]);
  });
}
