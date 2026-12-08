import 'dart:convert';

import 'package:sakina_swipe/features/sync/data/cloud_store.dart';
import 'package:sakina_swipe/features/sync/domain/sync_row.dart';
import 'package:sakina_swipe/features/sync/domain/sync_section.dart';

/// The cloud tables in memory. Rows pass through JSON, as they do over the
/// network.
class FakeCloudStore implements CloudStore {
  final _tables = <(String, String), Map<String, String>>{};

  /// Makes every call fail, as without internet.
  var isOffline = false;

  List<SyncRow> rows(String table, String userId) => [
    for (final row in (_tables[(table, userId)] ?? const {}).values)
      jsonDecode(row) as SyncRow,
  ];

  @override
  Future<List<SyncRow>> fetch(SyncSection section, String userId) async {
    _requireNetwork();
    return rows(section.table, userId).where(section.includes).toList();
  }

  @override
  Future<void> upsert(
    SyncSection section,
    String userId,
    List<SyncRow> rows,
  ) async {
    _requireNetwork();
    final table = _tables.putIfAbsent((section.table, userId), () => {});
    for (final row in rows) {
      table[section.keyOf(row)] = jsonEncode(row);
    }
  }

  @override
  Future<void> delete(
    SyncSection section,
    String userId,
    List<SyncRow> rows,
  ) async {
    _requireNetwork();
    for (final row in rows) {
      _tables[(section.table, userId)]?.remove(section.keyOf(row));
    }
  }

  void _requireNetwork() {
    if (isOffline) throw Exception('offline');
  }
}
