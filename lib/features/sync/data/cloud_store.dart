import 'package:sakina_swipe/features/sync/domain/sync_row.dart';
import 'package:sakina_swipe/features/sync/domain/sync_section.dart';

/// The user's tables in the cloud. Every call throws when it cannot be done.
abstract interface class CloudStore {
  Future<List<SyncRow>> fetch(SyncSection section, String userId);

  /// Inserts [rows], or replaces those with the same key.
  Future<void> upsert(SyncSection section, String userId, List<SyncRow> rows);

  /// Removes the rows that have the keys of [rows].
  Future<void> delete(SyncSection section, String userId, List<SyncRow> rows);
}
