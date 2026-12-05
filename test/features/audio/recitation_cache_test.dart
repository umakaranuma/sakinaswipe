import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/features/audio/data/recitation_cache.dart';

/// Only the two calls `fetch` makes; anything else fails the test.
class _Manager implements CacheManager {
  FileInfo? cached;
  Object? downloadError;
  int downloads = 0;

  @override
  Future<FileInfo?> getFileFromCache(
    String key, {
    bool ignoreMemCache = false,
  }) async => cached;

  @override
  Future<FileInfo> downloadFile(
    String url, {
    String? key,
    Map<String, String>? authHeaders,
    bool force = false,
  }) async {
    downloads++;
    throw downloadError!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final url = Uri.parse('https://cdn.test/audio/a.mp3');

  test('plays an expired copy even when the refresh fails', () async {
    final manager = _Manager()
      ..cached = FileInfo(
        await MemoryCacheSystem().createFile('a.mp3'),
        FileSource.Cache,
        DateTime(2000),
        url.toString(),
      )
      ..downloadError = Exception('offline');

    final path = await DiskRecitationCache(manager: manager).fetch(url);
    await pumpEventQueue();

    expect(path, endsWith('a.mp3'));
    expect(manager.downloads, 1);
  });

  test('translates a 404 into "not found"', () {
    final manager = _Manager()
      ..downloadError = const HttpExceptionWithStatus(404, 'missing');

    expect(
      DiskRecitationCache(manager: manager).fetch(url),
      throwsA(isA<RecitationNotFoundException>()),
    );
  });
}
