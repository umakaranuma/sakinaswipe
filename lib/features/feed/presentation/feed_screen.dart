import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/bookmarks/application/bookmarks_controller.dart';
import 'package:sakina_swipe/features/content/domain/content_catalog.dart';
import 'package:sakina_swipe/features/feed/domain/feed_filter.dart';
import 'package:sakina_swipe/features/feed/presentation/widgets/feed_filter_bar.dart';
import 'package:sakina_swipe/features/library/presentation/library_screen.dart';
import 'package:sakina_swipe/features/onboarding/domain/user_intent.dart';
import 'package:sakina_swipe/features/reader/presentation/card_deck.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/settings/presentation/settings_screen.dart';

/// Home: the vertical swipe feed.
class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  FeedFilter _filter = FeedFilter.forYou;

  @override
  Widget build(BuildContext context) {
    final intent = context.select<SettingsController, UserIntent?>(
      (controller) => controller.settings.intent,
    );
    final savedIds = _filter == FeedFilter.saved
        ? context.watch<BookmarksController>().ids
        : const <String>[];
    final cards = _filter.apply(
      context.read<ContentCatalog>(),
      intent: intent,
      savedIds: savedIds,
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                0,
                AppSpacing.xs,
                AppSpacing.md,
                0,
              ),
              child: Row(
                spacing: AppSpacing.xs,
                children: [
                  Expanded(
                    child: FeedFilterBar(
                      selected: _filter,
                      onSelected: (filter) => setState(() => _filter = filter),
                    ),
                  ),
                  CircleIconButton(
                    icon: Icons.collections_bookmark_outlined,
                    tooltip: 'Saved & Adhkar',
                    size: 40,
                    onPressed: () =>
                        Navigator.of(context).push(LibraryScreen.route()),
                  ),
                  CircleIconButton(
                    icon: Icons.tune,
                    tooltip: 'Settings',
                    size: 40,
                    onPressed: () =>
                        Navigator.of(context).push(SettingsScreen.route()),
                  ),
                ],
              ),
            ),
            Expanded(
              child: cards.isEmpty
                  ? _emptyState
                  : CardDeck(
                      // A new deck per filter starts again at the first card.
                      key: ValueKey((_filter, intent)),
                      cards: cards,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget get _emptyState => _filter == FeedFilter.saved
      ? const EmptyState(
          icon: Icons.bookmark_border,
          title: 'Nothing saved yet',
          message: 'Tap the bookmark on any card to keep it here.',
        )
      : const EmptyState(
          icon: Icons.auto_stories_outlined,
          title: 'No cards here yet',
          message: 'New remembrances for this filter are on the way.',
        );
}
