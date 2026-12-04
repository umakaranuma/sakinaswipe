import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/bookmarks/application/bookmarks_controller.dart';
import 'package:sakina_swipe/features/content/domain/content_catalog.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/library/presentation/widgets/routine_list.dart';
import 'package:sakina_swipe/features/library/presentation/widgets/saved_card_tile.dart';

class SavedCardsTab extends StatelessWidget {
  const SavedCardsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final ids = context.watch<BookmarksController>().ids;
    final cards = context.read<ContentCatalog>().byIds(ids);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        const RoutineList(routines: [RoutineKind.morning, RoutineKind.evening]),
        SectionHeader(
          title: 'Bookmarked Cards',
          trailing: '${cards.length} saved',
        ),
        if (cards.isEmpty)
          const EmptyState(
            icon: Icons.bookmark_border,
            title: 'Nothing saved yet',
            message: 'Tap the bookmark on any card to keep it here.',
          ),
        for (final card in cards)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: SavedCardTile(key: ValueKey(card.id), card: card),
          ),
      ],
    );
  }
}
