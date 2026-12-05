import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

/// Plays one local recitation file at a time.
abstract interface class RecitationPlayer {
  Stream<Duration> get positionStream;

  /// Playing/paused changes, including those the system causes, such as an
  /// incoming call or unplugged headphones.
  Stream<bool> get playingStream;

  Stream<void> get completionStream;
  Stream<Object> get errorStream;

  /// Prepares the file at [path] and returns its length, if known.
  Future<Duration?> open(String path);

  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> dispose();
}

class JustAudioRecitationPlayer implements RecitationPlayer {
  JustAudioRecitationPlayer({AudioPlayer? player})
    : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  /// Declares spoken audio, so the system pauses rather than talks over it.
  late final Future<void> _sessionReady = AudioSession.instance.then(
    (session) => session.configure(const AudioSessionConfiguration.speech()),
  );

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<bool> get playingStream => _player.playingStream.distinct();

  @override
  Stream<void> get completionStream => _player.processingStateStream
      .distinct()
      .where((state) => state == ProcessingState.completed)
      .map((_) {});

  @override
  Stream<Object> get errorStream => _player.errorStream;

  @override
  Future<Duration?> open(String path) async {
    await _sessionReady;
    return _player.setFilePath(path);
  }

  // `AudioPlayer.play` completes only when playback ends, so it is not awaited.
  @override
  Future<void> play() async => _player.play().ignore();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}
