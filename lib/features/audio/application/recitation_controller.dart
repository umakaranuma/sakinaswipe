import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/audio/data/recitation_player.dart';
import 'package:sakina_swipe/features/audio/domain/recitation_source.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';

enum PlaybackStatus { idle, loading, playing, paused }

/// Outcome of a play request, so the UI can explain failures.
enum PlayResult { ok, unavailable, failed }

class RecitationController extends ChangeNotifier {
  RecitationController({required this._player, required this._source}) {
    _subscriptions = [
      _player.positionStream.listen(_onPosition),
      _player.completionStream.listen((_) => stop()),
    ];
  }

  final RecitationPlayer _player;
  final RecitationSource _source;
  late final List<StreamSubscription<void>> _subscriptions;

  String? _cardId;
  PlaybackStatus _status = PlaybackStatus.idle;
  Duration _position = Duration.zero;
  Duration? _duration;

  PlaybackStatus statusOf(ContentCard card) =>
      card.id == _cardId ? _status : PlaybackStatus.idle;

  /// Time left for [card] while it is loaded, otherwise `null`.
  Duration? remainingOf(ContentCard card) {
    final duration = _duration;
    if (card.id != _cardId || duration == null) return null;
    return duration - _position;
  }

  /// Starts, pauses or resumes the recitation of [card].
  Future<PlayResult> toggle(ContentCard card) async {
    switch (statusOf(card)) {
      case PlaybackStatus.loading:
        return PlayResult.ok;
      case PlaybackStatus.playing:
        _setStatus(PlaybackStatus.paused);
        await _player.pause();
        return PlayResult.ok;
      case PlaybackStatus.paused:
        _setStatus(PlaybackStatus.playing);
        await _player.play();
        return PlayResult.ok;
      case PlaybackStatus.idle:
        return _start(card);
    }
  }

  Future<void> stop() async {
    if (_cardId == null) return;
    _clear();
    await _player.stop();
  }

  Future<void> clearCache() async {
    await stop();
    await _player.clearCache();
  }

  Future<PlayResult> _start(ContentCard card) async {
    final url = _source.urlFor(card);
    if (url == null) return PlayResult.unavailable;

    await stop();
    _cardId = card.id;
    _setStatus(PlaybackStatus.loading);

    try {
      final duration = await _player.load(url);
      // The user may have swiped away while the file was downloading.
      if (_cardId != card.id) return PlayResult.ok;

      _duration = duration;
      _setStatus(PlaybackStatus.playing);
      await _player.play();
      return PlayResult.ok;
    } on Exception catch (error) {
      debugPrint('Recitation failed for ${card.id}: $error');
      if (_cardId == card.id) _clear();
      return PlayResult.failed;
    }
  }

  void _onPosition(Duration position) {
    if (_status != PlaybackStatus.playing) return;
    _position = position;
    notifyListeners();
  }

  void _setStatus(PlaybackStatus status) {
    _status = status;
    notifyListeners();
  }

  void _clear() {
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
