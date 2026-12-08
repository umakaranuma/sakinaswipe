import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/bookmarks/application/bookmarks_controller.dart';
import 'package:sakina_swipe/features/sync/domain/merge_lists.dart';
import 'package:sakina_swipe/features/sync/domain/sync_row.dart';
import 'package:sakina_swipe/features/sync/domain/sync_section.dart';

/// Saved cards, most recent first. Cards saved on different devices are all
/// kept.
class BookmarksSection extends SyncSection {
  const BookmarksSection(this._controller);

  final BookmarksController _controller;

  @override
  String get table => 'bookmarks';

  @override
  List<String> get columns => const ['card_ids'];

  @override
  Listenable get changes => _controller;

  @override
  List<SyncRow> read() => [
    {'card_ids': _controller.ids},
  ];

  @override
  Future<void> write(List<SyncRow> rows) =>
      _controller.restore(_ids(rows.firstOrNull));

  @override
  Future<void> clear() => _controller.restore(const []);

  @override
  SyncRow? resolve({
    required SyncRow? base,
    required SyncRow? local,
    required SyncRow? remote,
    required bool isFirstSync,
  }) {
    if (local == null || remote == null) return local ?? remote;
    return {'card_ids': mergeLists(_ids(base), _ids(local), _ids(remote))};
  }

  static List<String> _ids(SyncRow? row) =>
      List<String>.from(row?['card_ids'] as List<Object?>? ?? const []);
}
