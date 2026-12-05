import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/core/widgets/future_content.dart';
import 'package:sakina_swipe/core/widgets/index_list.dart';
import 'package:sakina_swipe/core/widgets/numbered_tile.dart';
import 'package:sakina_swipe/core/widgets/search_field.dart';
import 'package:sakina_swipe/features/credits/presentation/credit_footer.dart';
import 'package:sakina_swipe/features/quran/application/reading_position_controller.dart';
import 'package:sakina_swipe/features/quran/data/quran_repository.dart';
import 'package:sakina_swipe/features/quran/domain/quran.dart';
import 'package:sakina_swipe/features/quran/domain/quran_credit.dart';
import 'package:sakina_swipe/features/quran/domain/surah.dart';
import 'package:sakina_swipe/features/quran/domain/verse.dart';
import 'package:sakina_swipe/features/quran/presentation/surah_screen.dart';
import 'package:sakina_swipe/features/quran/presentation/widgets/continue_reading_card.dart';

/// How the Quran's contents are listed.
enum _Listing {
  surahs('Surahs'),
  juz('Juz');

  const _Listing(this.label);

  final String label;
}

/// The contents of the Quran, with search and "continue reading".
class QuranTab extends StatefulWidget {
  const QuranTab({super.key});

  @override
  State<QuranTab> createState() => _QuranTabState();
}

class _QuranTabState extends State<QuranTab>
    with AutomaticKeepAliveClientMixin {
  _Listing _listing = _Listing.surahs;
  String _query = '';

  bool get _isSearching => _query.trim().isNotEmpty;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureContent<Quran>(
      load: context.read<QuranRepository>().load,
      builder: _contents,
    );
  }

  void _open(Quran quran, VerseRef ref) =>
      unawaited(Navigator.of(context).push(SurahScreen.route(quran, ref)));

  Widget _contents(BuildContext context, Quran quran) {
    final lastRead = context.watch<ReadingPositionController>().lastRead;
    final asVerse = VerseRef.tryParse(_query);
    final target = asVerse != null && quran.contains(asVerse) ? asVerse : null;

    return IndexList(
      search: SearchField(
        hint: 'Surah name, number or 2:255',
        onChanged: (value) => setState(() => _query = value),
      ),
      banner: !_isSearching && lastRead != null && quran.contains(lastRead)
          ? ContinueReadingCard(
              surah: quran.surah(lastRead.surah),
              ref: lastRead,
              onTap: () => _open(quran, lastRead),
            )
          : null,
      filters: _isSearching ? null : _listingPills,
      tiles: [
        if (target != null) _verseTile(quran, target),
        if (_isSearching || _listing == _Listing.surahs)
          for (final surah in quran.search(_query)) _surahTile(quran, surah)
        else
          for (var juz = 1; juz <= quran.juzStarts.length; juz++)
            _juzTile(quran, juz),
      ],
      emptyMessage: 'No surah matches that.',
      footer: const CreditFooter(line: quranCreditLine),
    );
  }

  Widget get _listingPills => Row(
    spacing: AppSpacing.xs,
    children: [
      for (final listing in _Listing.values)
        FilterPill(
          label: listing.label,
          isSelected: listing == _listing,
          onTap: () => setState(() => _listing = listing),
        ),
    ],
  );

  Widget _surahTile(Quran quran, Surah surah) => NumberedTile(
    number: surah.number,
    title: surah.name,
    subtitle: surah.summary,
    trailing: Text(
      surah.arabicName,
      textDirection: TextDirection.rtl,
      style: AppTypography.arabicDisplay.copyWith(fontSize: 20),
    ),
    onTap: () => _open(quran, VerseRef(surah.number, 1)),
  );

  Widget _juzTile(Quran quran, int juz) {
    final start = quran.juzStarts[juz - 1];
    return NumberedTile(
      number: juz,
      title: 'Juz $juz',
      subtitle: 'Starts at ${quran.surah(start.surah).name} $start',
      onTap: () => _open(quran, start),
    );
  }

  Widget _verseTile(Quran quran, VerseRef ref) => NumberedTile(
    number: ref.surah,
    title: 'Go to verse $ref',
    subtitle: quran.surah(ref.surah).name,
    onTap: () => _open(quran, ref),
  );
}
