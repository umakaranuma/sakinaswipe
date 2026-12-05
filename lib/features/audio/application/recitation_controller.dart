import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/audio/data/recitation_cache.dart';
import 'package:sakina_swipe/features/audio/data/recitation_player.dart';
import 'package:sakina_swipe/features/audio/domain/recitation_source.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';

enum PlaybackStatus { idle, loading, playing, paused }

/// Outcome of a play request, so the UI can explain failures.
enum PlayResult { ok, unavailable, failed }

/// Owns playback: which card is loaded and what it is doing.
class RecitationController extends ChangeNotifier {
  RecitationController({
    required this._player,
    required this._cache,
    required this._source,
    this._downloadTimeout = const Duration(seconds: 30),
  }) {
    _subscriptions = [
      _player.positionStream.listen(_onPosition),
      _player.playingStream.listen(_onPlayingChanged),
      _player.completionStream.listen((_) => stop()),
      _player.errorStream.listen(_onPlayerError),
    ];
  }

  final RecitationPlayer _player;
  final RecitationCache _cache;
  final RecitationSource _source;
  final Duration _downloadTimeout;
  late final List<StreamSubscription<Object?>> _subscriptions;

  String? _cardId;
  PlaybackStatus _status = PlaybackStatus.idle;
  Duration _position = Duration.zero;
  Duration? _duration;

  /// Increases with every start and stop. A download or load that finds the
  /// number has moved on has been superseded and must not touch anything.
  int _request = 0;

  PlaybackStatus statusOf(ContentCard card) =>
      card.id == _cardId ? _status : PlaybackStatus.idle;

  /// The card being heard right now, if any.
  String? get playingCardId =>
      _status == PlaybackStatus.playing ? _cardId : null;

  /// Time left for [card] while it is loaded, otherwise `null`.
  Duration? remainingOf(ContentCard card) {
    final duration = _duration;
    if (card.id != _cardId || duration == null) return null;
    final remaining = duration - _position;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Starts, pauses or resumes the recitation of [card]. Toggling while it is
  /// still loading cancels it.
  Future<PlayResult> toggle(ContentCard card) async {
    switch (statusOf(card)) {
      case PlaybackStatus.idle:
        return _start(card);
      case PlaybackStatus.loading:
        await stop();
      case PlaybackStatus.playing:
        _setStatus(PlaybackStatus.paused);
        await _player.pause();
      case PlaybackStatus.paused:
        _setStatus(PlaybackStatus.playing);
        await _player.play();
    }
    return PlayResult.ok;
  }

  Future<void> stop() async {
    if (_cardId == null) return;
    _reset();
    await _player.stop();
  }

  Future<PlayResult> _start(ContentCard card) async {
    final url = _source.urlFor(card);
    if (url == null) return PlayResult.unavailable;

    final request = ++_request;
    bool isSuperseded() => request != _request;

    _cardId = card.id;
    _duration = null;
    _position = Duration.zero;
    _setStatus(PlaybackStatus.loading);

    try {
      await _player.stop();
      final path = await _cache.fetch(url).timeout(_downloadTimeout);
      if (isSuperseded()) return PlayResult.ok;

      final duration = await _open(url, path, isSuperseded);
      if (isSuperseded()) return PlayResult.ok;

      _duration = duration;
      _setStatus(PlaybackStatus.playing);
      await _player.play();
      return PlayResult.ok;
    } on Exception catch (error) {
      if (isSuperseded()) return PlayResult.ok;
      debugPrint('Recitation failed for ${card.id}: $error');
      _reset();
      return error is RecitationNotFoundException
          ? PlayResult.unavailable
          : PlayResult.failed;
    }
  }

  Future<Duration?> _open(
    Uri url,
    String path,
    bool Function() isSuperseded,
  ) async {
    try {
      return await _player.open(path);
    } on Exception {
      // A damaged download would otherwise fail forever.
      if (!isSuperseded()) await _cache.evict(url);
      rethrow;
    }
  }

  void _onPosition(Duration position) {
    if (_status != PlaybackStatus.playing) return;
    _position = position;
    notifyListeners();
  }

  void _onPlayingChanged(bool isPlaying) {
    if (_status == PlaybackStatus.playing && !isPlaying) {
      _setStatus(PlaybackStatus.paused);
    } else if (_status == PlaybackStatus.paused && isPlaying) {
      _setStatus(PlaybackStatus.playing);
    }
  }

  void _onPlayerError(Object error) {
    // Errors while loading surface through `_start`.
    if (_status == PlaybackStatus.loading) return;
    debugPrint('Playback stopped: $error');
    unawaited(stop());
  }

  void _setStatus(PlaybackStatus status) {
    _status = status;
    notifyListeners();
  }

  void _reset() {
    _request++;
    _cardId = null;
    _duration = null;
    _position = Duration.zero;
    _setStatus(PlaybackStatus.idle);
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    unawaited(_player.dispose());
    super.dispose();
  }
}
