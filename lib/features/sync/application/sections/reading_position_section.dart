import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/quran/application/reading_position_controller.dart';
import 'package:sakina_swipe/features/quran/domain/verse.dart';
import 'package:sakina_swipe/features/sync/domain/sync_row.dart';
import 'package:sakina_swipe/features/sync/domain/sync_section.dart';

/// Where the user stopped reading the Quran.
class ReadingPositionSection extends SyncSection {
  const ReadingPositionSection(this._controller);

  final ReadingPositionController _controller;

  @override
  String get table => 'reading_positions';

  @override
  List<String> get columns => const ['surah', 'verse'];

  @override
  Listenable get changes => _controller;

  @override
  List<SyncRow> read() {
    final ref = _controller.lastRead;
    return [
      if (ref != null) {'surah': ref.surah, 'verse': ref.verse},
    ];
  }

  @override
  Future<void> write(List<SyncRow> rows) {
    final row = rows.firstOrNull;
    return _controller.restore(
      row == null ? null : VerseRef(row['surah']! as int, row['verse']! as int),
    );
  }

  @override
  Future<void> clear() => _controller.restore(null);
}
