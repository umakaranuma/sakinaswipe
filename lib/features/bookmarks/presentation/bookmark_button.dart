import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/features/bookmarks/application/bookmarks_controller.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';

class BookmarkButton extends StatelessWidget {
  const BookmarkButton({required this.card, super.key});

  final ContentCard card;

  @override
  Widget build(BuildContext context) {
    final isSaved = context.select<BookmarksController, bool>(
      (bookmarks) => bookmarks.contains(card.id),
    );

    return CircleIconButton(
      icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
      tooltip: isSaved ? 'Remove from saved' : 'Save',
      onPressed: () => context.read<BookmarksController>().toggle(card.id),
    );
  }
}
