import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/sync/domain/sync_row.dart';

/// One kind of the user's data, kept both on the device and in a table.
abstract class SyncSection {
  const SyncSection();

  String get table;

  /// The columns this section reads and writes, besides the owner.
  List<String> get columns;

  /// What tells a user's rows apart; `null` for one row per user.
  String? get keyColumn => null;

  /// Narrows what is synced, for tables where only some rows matter now.
  Map<String, Object> get filter => const {};

  /// The most rows worth fetching, highest keys first.
  int get limit => 1000;

  /// Notifies when the data on the device changes.
  Listenable get changes;

  /// What the device holds.
  List<SyncRow> read();

  /// Replaces what the device holds.
  Future<void> write(List<SyncRow> rows);

  /// Forgets what the device holds, when its owner leaves.
  Future<void> clear();

  String keyOf(SyncRow row) => keyColumn == null ? '' : '${row[keyColumn]}';

  bool includes(SyncRow row) =>
      filter.entries.every((entry) => row[entry.key] == entry.value);

  /// Decides one row. [base] is how it was when the device and the account
  /// last agreed; `null` stands for no row, so returning it deletes.
  ///
  /// The side that changed it since then wins, and this device wins a tie. The
  /// first time, the account's row wins and rows only the device has are kept.
  SyncRow? resolve({
    required SyncRow? base,
    required SyncRow? local,
    required SyncRow? remote,
    required bool isFirstSync,
  }) {
    if (isFirstSync) return remote ?? local;
    return isSameRow(local, base) ? remote : local;
  }
}
