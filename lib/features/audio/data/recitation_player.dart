import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:just_audio/just_audio.dart';

/// Plays one recitation at a time.
abstract interface class RecitationPlayer {
  Stream<Duration> get positionStream;
  Stream<void> get completionStream;

  /// Prepares [url] for playback and returns its length, if known.
  Future<Duration?> load(Uri url);

  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> clearCache();
  Future<void> dispose();
}

/// Downloads each recitation once and plays it from disk afterwards.
class CachingRecitationPlayer implements RecitationPlayer {
  CachingRecitationPlayer({AudioPlayer? player, CacheManager? cache})
    : _player = player ?? AudioPlayer(),
      _cache = cache ?? _defaultCache();

  final AudioPlayer _player;
  final CacheManager _cache;

  static CacheManager _defaultCache() => CacheManager(
    Config(
      'recitations',
      stalePeriod: const Duration(days: 180),
      maxNrOfCacheObjects: 1000,
    ),
  );

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<void> get completionStream => _player.processingStateStream
      .where((state) => state == ProcessingState.completed)
      .map((_) {});

  @override
  Future<Duration?> load(Uri url) async {
    final file = await _cache.getSingleFile(url.toString());
    return _player.setFilePath(file.path);
  }

  // `AudioPlayer.play` completes only when playback ends, so it is not awaited.
  @override
  Future<void> play() async => _player.play().ignore();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> clearCache() => _cache.emptyCache();

  @override
  Future<void> dispose() => _player.dispose();
}
