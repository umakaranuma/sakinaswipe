import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/core/utils/formats.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/history/application/history_controller.dart';
import 'package:sakina_swipe/features/history/data/history_repository.dart';
import 'package:sakina_swipe/features/history/domain/day_record.dart';
import 'package:sakina_swipe/features/sync/domain/sync_row.dart';
import 'package:sakina_swipe/features/sync/domain/sync_section.dart';

/// The record of each day, behind the streaks. A day is never lost, and keeps
/// the most that either side saw.
class HistorySection extends SyncSection {
  const HistorySection(this._controller, {this._clock = DateTime.now});

  final HistoryController _controller;
  final DateTime Function() _clock;

  @override
  String get table => 'daily_records';

  @override
  List<String> get columns => const [
    'day',
    'prayers_prayed',
    'prayers_tracked',
    'recitations',
    'routines',
  ];

  @override
  String get keyColumn => 'day';

  @override
  int get limit => HistoryRepository.maxDays;

  @override
  Listenable get changes => _controller;

  @override
  List<SyncRow> read() => [
    for (final MapEntry(:key, :value) in _controller.days.entries)
      {
        'day': key,
        'prayers_prayed': value.prayersPrayed,
        'prayers_tracked': value.prayersTracked,
        'recitations': value.recitations,
        'routines': [for (final routine in value.routines) routine.name]
          ..sort(),
      },
  ];

  @override
  Future<void> write(List<SyncRow> rows) => _controller.restore({
    for (final row in rows)
      row['day']! as String: DayRecord(
        prayersPrayed: row['prayers_prayed']! as int,
        prayersTracked: row['prayers_tracked']! as int,
        recitations: row['recitations']! as int,
        routines: {
          for (final name in _routines(row))
            ?RoutineKind.values.asNameMap()[name],
        },
      ),
  });

  @override
  Future<void> clear() => _controller.restore(const {});

  @override
  SyncRow? resolve({
    required SyncRow? base,
    required SyncRow? local,
    required SyncRow? remote,
    required bool isFirstSync,
  }) {
    if (local == null || remote == null) return local ?? remote;

    int most(String column) =>
        max(local[column]! as int, remote[column]! as int);
    // Today's prayers follow today's ticks, which can also be undone.
    final isToday = local['day'] == dayKey(_clock());
    int prayers(String column) =>
        isToday ? local[column]! as int : most(column);

    return {
      'day': local['day'],
      'prayers_prayed': prayers('prayers_prayed'),
      'prayers_tracked': prayers('prayers_tracked'),
      'recitations': most('recitations'),
      'routines': {..._routines(local), ..._routines(remote)}.toList()..sort(),
    };
  }

  static List<String> _routines(SyncRow row) =>
      List<String>.from(row['routines'] as List<Object?>? ?? const []);
}
