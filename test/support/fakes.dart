import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:sakina_swipe/features/audio/data/recitation_cache.dart';
import 'package:sakina_swipe/features/audio/data/recitation_player.dart';
import 'package:sakina_swipe/features/reminders/data/reminder_scheduler.dart';
import 'package:sakina_swipe/features/reminders/domain/reminder.dart';
import 'package:sakina_swipe/features/share/data/share_gateway.dart';

class FakeRecitationPlayer implements RecitationPlayer {
  final playing = StreamController<bool>.broadcast(sync: true);
  final completion = StreamController<void>.broadcast(sync: true);
  final log = <String>[];
  Exception? openError;

  @override
  Stream<Duration> get positionStream => const Stream.empty();

  @override
  Stream<bool> get playingStream => playing.stream;

  @override
  Stream<void> get completionStream => completion.stream;

  @override
  Stream<Object> get errorStream => const Stream.empty();

  @override
  Future<Duration?> open(String path) async {
    if (openError case final error?) throw error;
    log.add('open $path');
    return const Duration(seconds: 18);
  }

  @override
  Future<void> play() async => log.add('play');

  @override
  Future<void> pause() async => log.add('pause');

  @override
  Future<void> stop() async => log.add('stop');

  @override
  Future<void> dispose() async {
    await playing.close();
    await completion.close();
  }
}

class FakeRecitationCache implements RecitationCache {
  final evicted = <Uri>[];
  Exception? fetchError;

  /// When set, downloads wait until the test completes the matching entry.
  Map<Uri, Completer<String>>? pending;

  @override
  Future<String> fetch(Uri url) {
    if (fetchError case final error?) return Future.error(error);
    final waiting = pending;
    if (waiting == null) return Future.value('/cache${url.path}');
    return (waiting[url] = Completer<String>()).future;
  }

  @override
  Future<void> evict(Uri url) async => evicted.add(url);

  @override
  Future<void> clear() async {}
}

class FakeReminderScheduler implements ReminderScheduler {
  bool permissionGranted = true;
  final applied = <Reminder>[];

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> apply(Reminder reminder) async => applied.add(reminder);
}

class FakeShareGateway implements ShareGateway {
  final copied = <String>[];

  @override
  Future<void> shareImage(Uint8List png, {required Rect origin}) async {}

  @override
  Future<bool> saveImage(Uint8List png) async => true;

  @override
  Future<void> copyText(String text) async => copied.add(text);
}
