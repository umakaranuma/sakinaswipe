import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:sakina_swipe/features/audio/data/recitation_player.dart';
import 'package:sakina_swipe/features/reminders/data/reminder_scheduler.dart';
import 'package:sakina_swipe/features/reminders/domain/reminder.dart';
import 'package:sakina_swipe/features/share/data/share_gateway.dart';

class FakeRecitationPlayer implements RecitationPlayer {
  final completion = StreamController<void>.broadcast();
  final log = <String>[];
  Exception? loadError;

  @override
  Stream<Duration> get positionStream => const Stream.empty();

  @override
  Stream<void> get completionStream => completion.stream;

  @override
  Future<Duration?> load(Uri url) async {
    if (loadError case final error?) throw error;
    log.add('load $url');
    return const Duration(seconds: 18);
  }

  @override
  Future<void> play() async => log.add('play');

  @override
  Future<void> pause() async => log.add('pause');

  @override
  Future<void> stop() async => log.add('stop');

  @override
  Future<void> clearCache() async => log.add('clearCache');

  @override
  Future<void> dispose() => completion.close();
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
