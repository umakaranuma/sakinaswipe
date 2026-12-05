import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// The server has no recitation at the requested address.
class RecitationNotFoundException implements Exception {
  const RecitationNotFoundException(this.url);

  final Uri url;

  @override
  String toString() => 'No recitation at $url';
}

/// Local copies of recitation files.
abstract interface class RecitationCache {
  /// Path of a local copy of [url], downloading it first if there is none.
  ///
  /// Throws [RecitationNotFoundException] if the server does not have it.
  Future<String> fetch(Uri url);

  /// Size in bytes of the local copy of [url], or `null` if there is none.
  Future<int?> sizeOf(Uri url);

  /// Forgets one file, e.g. because it turned out to be unplayable.
  Future<void> evict(Uri url);

  Future<void> clear();
}

/// Keeps each recitation on disk so it plays offline after the first listen.
class DiskRecitationCache implements RecitationCache {
  DiskRecitationCache({CacheManager? manager})
    : _manager = manager ?? _defaultManager();

  final CacheManager _manager;

  static CacheManager _defaultManager() => CacheManager(
    Config(
      'recitations',
      stalePeriod: const Duration(days: 180),
      maxNrOfCacheObjects: 1000,
    ),
  );

  @override
  Future<String> fetch(Uri url) async {
    final key = url.toString();
    final cached = await _manager.getFileFromCache(key);
    if (cached != null) {
      // An expired copy is still played straight away, so that being offline
      // never blocks it; a fresh one is fetched for next time.
      if (cached.validTill.isBefore(DateTime.now())) {
        unawaited(_refresh(key));
      }
      return cached.file.path;
    }

    try {
      return (await _manager.downloadFile(key)).file.path;
    } on HttpExceptionWithStatus catch (error) {
      if (error.statusCode == 404) throw RecitationNotFoundException(url);
      rethrow;
    }
  }

  @override
  Future<int?> sizeOf(Uri url) async {
    final cached = await _manager.getFileFromCache(url.toString());
    if (cached == null || !await cached.file.exists()) return null;
    return cached.file.length();
  }

  @override
  Future<void> evict(Uri url) => _manager.removeFile(url.toString());

  @override
  Future<void> clear() => _manager.emptyCache();

  Future<void> _refresh(String key) async {
    try {
      await _manager.downloadFile(key);
    } on Exception catch (error) {
      debugPrint('Keeping the cached copy of $key: $error');
    }
  }
}
