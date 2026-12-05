import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/audio/data/recitation_cache.dart';
import 'package:sakina_swipe/features/audio/domain/recitation_source.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/content_catalog.dart';

enum DownloadResult { ok, unavailable, failed }

/// Knows which recitations are on the device, and adds or removes them.
class DownloadsController extends ChangeNotifier {
  DownloadsController({
    required this._catalog,
    required this._cache,
    required this._source,
    required this._playback,
    this._downloadTimeout = const Duration(seconds: 30),
  }) {
    _playback.addListener(_onPlaybackChanged);
  }

  final ContentCatalog _catalog;
  final RecitationCache _cache;
  final RecitationSource _source;
  final RecitationController _playback;
  final Duration _downloadTimeout;

  /// Bytes on disk, by card id. Cards without a local copy are absent.
  final Map<String, int> _sizes = {};

  String? _downloadingId;

  /// Increases whenever a download run starts or is stopped.
  int _run = 0;

  /// Increases whenever everything is deleted.
  int _wipes = 0;

  /// Every card that has a recording, downloaded or not.
  List<ContentCard> get available => [
    for (final card in _catalog.cards)
      if (_source.urlFor(card) != null) card,
  ];

  List<ContentCard> get downloaded => [
    for (final card in available)
      if (_sizes.containsKey(card.id)) card,
  ];

  List<ContentCard> get notDownloaded => [
    for (final card in available)
      if (!_sizes.containsKey(card.id)) card,
  ];

  int get totalBytes => _sizes.values.fold(0, (sum, size) => sum + size);

  int? sizeOf(ContentCard card) => _sizes[card.id];

  bool get isDownloading => _downloadingId != null;

  bool isDownloadingCard(ContentCard card) => card.id == _downloadingId;

  /// Re-reads what is on the device.
  Future<void> refresh() async {
    final sizes = <String, int>{};
    for (final card in available) {
      final size = await _cache.sizeOf(_source.urlFor(card)!);
      if (size != null) sizes[card.id] = size;
    }
    _sizes
      ..clear()
      ..addAll(sizes);
    notifyListeners();
  }

  Future<DownloadResult> download(ContentCard card) => _downloadEach([card]);

  Future<DownloadResult> downloadAll() => _downloadEach(notDownloaded);

  /// Stops after the file that is currently arriving.
  void stopDownloading() {
    _run++;
    _downloadingId = null;
    notifyListeners();
  }

  Future<void> remove(ContentCard card) async {
    final url = _source.urlFor(card);
    if (url == null) return;
    if (_playback.statusOf(card) != PlaybackStatus.idle) {
      await _playback.stop();
    }
    await _cache.evict(url);
    _sizes.remove(card.id);
    notifyListeners();
  }

  Future<void> removeAll() async {
    _wipes++;
    stopDownloading();
    await _playback.stop();
    await _cache.clear();
    _sizes.clear();
    notifyListeners();
  }

  /// Downloads one file at a time. Does nothing while a run is in progress.
  Future<DownloadResult> _downloadEach(List<ContentCard> cards) async {
    if (isDownloading) return DownloadResult.ok;

    final run = ++_run;
    var result = DownloadResult.ok;
    try {
      for (final card in cards) {
        if (run != _run) break;
        _downloadingId = card.id;
        notifyListeners();
        try {
          await _downloadOne(card);
        } on RecitationNotFoundException {
          result = DownloadResult.unavailable;
        }
      }
    } on Exception catch (error) {
      // Most likely offline, so the remaining files would fail too.
      debugPrint('Download stopped: $error');
      if (run == _run) result = DownloadResult.failed;
    }
    if (run == _run) {
      _downloadingId = null;
      notifyListeners();
    }
    return result;
  }

  Future<void> _downloadOne(ContentCard card) async {
    final url = _source.urlFor(card);
    if (url == null) return;

    final wipes = _wipes;
    await _cache.fetch(url).timeout(_downloadTimeout);
    // The file landed after the user deleted everything.
    if (wipes != _wipes) return _cache.evict(url);
    await _measure(card);
  }

  Future<void> _measure(ContentCard card) async {
    final size = await _cache.sizeOf(_source.urlFor(card)!);
    if (size == null) return;
    _sizes[card.id] = size;
    notifyListeners();
  }

  /// Listening to a card downloads it, so it joins the list.
  void _onPlaybackChanged() {
    final id = _playback.playingCardId;
    if (id == null || _sizes.containsKey(id)) return;
    for (final card in _catalog.byIds([id])) {
      unawaited(_measure(card));
    }
  }

  @override
  void dispose() {
    _playback.removeListener(_onPlaybackChanged);
    super.dispose();
  }
}
