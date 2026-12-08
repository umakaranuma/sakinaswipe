import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/core/utils/formats.dart';
import 'package:sakina_swipe/features/prayers/application/prayers_controller.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/sync/domain/merge_lists.dart';
import 'package:sakina_swipe/features/sync/domain/sync_row.dart';
import 'package:sakina_swipe/features/sync/domain/sync_section.dart';

/// What has been ticked and counted today. Ticks made on different devices add
/// up.
class DailyTicksSection extends SyncSection {
  const DailyTicksSection(
    this._prayers,
    this._progress, {
    this._clock = DateTime.now,
  });

  final PrayersController _prayers;
  final DailyProgressController _progress;
  final DateTime Function() _clock;

  @override
  String get table => 'daily_ticks';

  @override
  List<String> get columns => const ['day', 'prayed_ids', 'counts'];

  @override
  String get keyColumn => 'day';

  @override
  Map<String, Object> get filter => {'day': dayKey(_clock())};

  @override
  Listenable get changes => Listenable.merge([_prayers, _progress]);

  @override
  List<SyncRow> read() => [
    ?_row(_prayers.prayedIds.toList(), _progress.counts),
  ];

  @override
  Future<void> write(List<SyncRow> rows) async {
    final row = rows.firstOrNull;
    await _prayers.restorePrayed({..._ids(row)});
    await _progress.restore(_counts(row));
  }

  @override
  Future<void> clear() => write(const []);

  @override
  SyncRow? resolve({
    required SyncRow? base,
    required SyncRow? local,
    required SyncRow? remote,
    required bool isFirstSync,
  }) {
    final before = _counts(base);
    final here = _counts(local);
    final there = _counts(remote);

    int merged(String key) {
      final was = before[key] ?? 0;
      final mine = here[key] ?? 0;
      final theirs = there[key] ?? 0;
      if (mine == was) return theirs;
      return theirs == was ? mine : max(mine, theirs);
    }

    return _row(mergeLists(_ids(base), _ids(local), _ids(remote)), {
      for (final key in {...here.keys, ...there.keys}) key: merged(key),
    });
  }

  /// `null` when nothing is ticked or counted.
  SyncRow? _row(List<int> prayedIds, Map<String, int> counts) {
    final counted = {
      for (final MapEntry(:key, :value) in counts.entries)
        if (value > 0) key: value,
    };
    if (prayedIds.isEmpty && counted.isEmpty) return null;
    return {
      'day': dayKey(_clock()),
      'prayed_ids': [...prayedIds]..sort(),
      'counts': counted,
    };
  }

  static List<int> _ids(SyncRow? row) =>
      List<int>.from(row?['prayed_ids'] as List<Object?>? ?? const []);

  static Map<String, int> _counts(SyncRow? row) => Map<String, int>.from(
    row?['counts'] as Map<String, Object?>? ?? const <String, Object?>{},
  );
}
