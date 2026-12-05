import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/features/quran/application/reading_position_controller.dart';
import 'package:sakina_swipe/features/quran/domain/quran.dart';
import 'package:sakina_swipe/features/quran/domain/surah.dart';
import 'package:sakina_swipe/features/quran/domain/verse.dart';
import 'package:sakina_swipe/features/quran/presentation/widgets/surah_footer.dart';
import 'package:sakina_swipe/features/quran/presentation/widgets/surah_header.dart';
import 'package:sakina_swipe/features/quran/presentation/widgets/verse_number_dialog.dart';
import 'package:sakina_swipe/features/quran/presentation/widgets/verse_tile.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/reading_sheet.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

/// Reads one surah from a chosen verse, remembering how far the reader got.
class SurahScreen extends StatefulWidget {
  const SurahScreen({required this.quran, required this.start, super.key});

  static Route<void> route(Quran quran, VerseRef start) => MaterialPageRoute(
    builder: (_) => SurahScreen(quran: quran, start: start),
  );

  final Quran quran;
  final VerseRef start;

  @override
  State<SurahScreen> createState() => _SurahScreenState();
}

class _SurahScreenState extends State<SurahScreen> {
  /// A verse is the one being read until its end scrolls above this fraction of
  /// the screen.
  static const _readLine = 0.15;

  final _scroll = ItemScrollController();
  final _positions = ItemPositionsListener.create();
  late final ReadingPositionController _reading;

  Surah get _surah => widget.quran.surah(widget.start.surah);

  /// The list is the header, then verse `n` at index `n`, then the footer.
  /// Opening at the first verse shows the header above it.
  int _indexOf(int verse) => verse == 1 ? 0 : verse;

  @override
  void initState() {
    super.initState();
    _reading = context.read<ReadingPositionController>();
    _positions.itemPositions.addListener(_markTopVerse);
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_markTopVerse);
    super.dispose();
  }

  void _markTopVerse() {
    final visible = [
      for (final position in _positions.itemPositions.value)
        if (position.itemTrailingEdge > _readLine) position.index,
    ];
    if (visible.isEmpty) return;
    final verse = visible.reduce(math.min).clamp(1, _surah.verseCount);
    unawaited(_reading.markRead(VerseRef(_surah.number, verse)));
  }

  Future<void> _goToVerse() async {
    final verse = await askVerseNumber(context, last: _surah.verseCount);
    if (verse == null || !mounted) return;
    _scroll.jumpTo(index: _indexOf(verse));
  }

  void _openSurah(int number) => unawaited(
    Navigator.of(
      context,
    ).pushReplacement(SurahScreen.route(widget.quran, VerseRef(number, 1))),
  );

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>().settings;
    final surah = _surah;
    final verses = widget.quran.versesOf(surah.number);

    return Scaffold(
      appBar: AppBar(
        title: Text(surah.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.pin_outlined),
            tooltip: 'Go to verse',
            onPressed: _goToVerse,
          ),
          IconButton(
            icon: const Icon(Icons.text_fields),
            tooltip: 'Reading settings',
            onPressed: () => showReadingSheet(context),
          ),
        ],
      ),
      body: SafeArea(
        child: ScrollablePositionedList.builder(
          itemScrollController: _scroll,
          itemPositionsListener: _positions,
          initialScrollIndex: _indexOf(widget.start.verse),
          padding: AppSpacing.screen,
          itemCount: verses.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) {
              return SurahHeader(
                surah: surah,
                basmala: widget.quran.basmalaOf(surah.number),
                theme: settings.readingTheme,
              );
            }
            if (index > verses.length) {
              return SurahFooter(
                quran: widget.quran,
                surah: surah,
                onOpen: _openSurah,
              );
            }
            return VerseTile(
              surah: surah,
              verse: verses[index - 1],
              settings: settings,
            );
          },
        ),
      ),
    );
  }
}
