import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/core/widgets/future_content.dart';
import 'package:sakina_swipe/core/widgets/index_list.dart';
import 'package:sakina_swipe/core/widgets/numbered_tile.dart';
import 'package:sakina_swipe/core/widgets/search_field.dart';
import 'package:sakina_swipe/features/credits/presentation/credit_footer.dart';
import 'package:sakina_swipe/features/duas/data/dua_book_repository.dart';
import 'package:sakina_swipe/features/duas/domain/dua_book.dart';
import 'package:sakina_swipe/features/duas/domain/dua_chapter.dart';
import 'package:sakina_swipe/features/duas/domain/dua_credit.dart';
import 'package:sakina_swipe/features/duas/presentation/chapter_screen.dart';

/// The chapters of Hisn al-Muslim, with search and topics.
class DuaBookTab extends StatefulWidget {
  const DuaBookTab({super.key});

  @override
  State<DuaBookTab> createState() => _DuaBookTabState();
}

class _DuaBookTabState extends State<DuaBookTab>
    with AutomaticKeepAliveClientMixin {
  String? _topicId;
  String _query = '';

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureContent<DuaBook>(
      load: context.read<DuaBookRepository>().load,
      builder: _contents,
    );
  }

  Widget _contents(BuildContext context, DuaBook book) {
    return IndexList(
      search: SearchField(
        hint: 'Search duas, e.g. rain or travel',
        onChanged: (value) => setState(() => _query = value),
      ),
      filters: _topicPills(book),
      tiles: [
        for (final chapter in book.search(_query, topicId: _topicId))
          _tile(book, chapter),
      ],
      emptyMessage: 'No chapter matches that.',
      footer: const CreditFooter(line: duaCreditLine),
    );
  }

  Widget _topicPills(DuaBook book) {
    Widget pill(String label, String? id) => FilterPill(
      label: label,
      isSelected: id == _topicId,
      onTap: () => setState(() => _topicId = id),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          pill('All', null),
          for (final topic in book.topics) pill(topic.label, topic.id),
        ],
      ),
    );
  }

  Widget _tile(DuaBook book, DuaChapter chapter) {
    final count = chapter.entries.length;
    return NumberedTile(
      number: chapter.number,
      title: chapter.title,
      subtitle: count == 1 ? '1 item' : '$count items',
      onTap: () => unawaited(
        Navigator.of(context).push(ChapterScreen.route(book, chapter.number)),
      ),
    );
  }
}
