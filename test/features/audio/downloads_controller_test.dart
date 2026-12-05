import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/features/audio/application/downloads_controller.dart';
import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/audio/data/recitation_cache.dart';
import 'package:sakina_swipe/features/audio/domain/recitation_source.dart';

import '../../support/fakes.dart';
import '../../support/test_dependencies.dart';

void main() {
  final catalog = loadBundledCatalog();
  const source = RecitationSource(cdnBaseUrl: 'https://cdn.test');
  final first = catalog.cards[0];

  late FakeRecitationCache cache;
  late RecitationController playback;
  late DownloadsController downloads;

  setUp(() {
    cache = FakeRecitationCache();
    playback = RecitationController(
      player: FakeRecitationPlayer(),
      cache: cache,
      source: source,
    );
    downloads = DownloadsController(
      catalog: catalog,
      cache: cache,
      source: source,
      playback: playback,
    );
  });

  test('lists only cards that have a recording', () {
    expect(downloads.available, catalog.cards.where((c) => c.hasRecitation));
    expect(downloads.downloaded, isEmpty);
  });

  test('finds files that are already on the device', () async {
    cache.stored[source.urlFor(first)!] = 1024;

    await downloads.refresh();

    expect(downloads.downloaded, [first]);
    expect(downloads.totalBytes, 1024);
  });

  test('downloads everything, then deletes one', () async {
    expect(await downloads.downloadAll(), DownloadResult.ok);
    expect(downloads.notDownloaded, isEmpty);

    await downloads.remove(first);

    expect(downloads.notDownloaded, [first]);
    expect(cache.evicted, [source.urlFor(first)]);
  });

  test('a card joins the list once it has been played', () async {
    await playback.toggle(first);
    await pumpEventQueue();

    expect(downloads.downloaded, [first]);
  });

  test('stops at the first network failure', () async {
    cache.fetchError = Exception('offline');

    expect(await downloads.downloadAll(), DownloadResult.failed);
    expect(downloads.isDownloading, isFalse);
  });

  test('carries on past a file the server does not have', () async {
    cache.fetchError = RecitationNotFoundException(source.urlFor(first)!);

    expect(await downloads.downloadAll(), DownloadResult.unavailable);
    expect(downloads.isDownloading, isFalse);
  });

  test('a file arriving after "delete all" is not kept', () async {
    cache.pending = {};
    final running = downloads.download(first);
    await pumpEventQueue();

    await downloads.removeAll();
    cache.pending![source.urlFor(first)]!.complete('late.mp3');
    await running;

    expect(cache.stored, isEmpty);
    expect(downloads.downloaded, isEmpty);
  });
}
