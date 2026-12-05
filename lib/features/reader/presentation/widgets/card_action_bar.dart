import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/features/audio/presentation/listen_button.dart';
import 'package:sakina_swipe/features/bookmarks/presentation/bookmark_button.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/share/presentation/share_screen.dart';

/// Controls for the card currently on screen.
class CardActionBar extends StatelessWidget {
  const CardActionBar({required this.card, this.counter, super.key});

  final ContentCard card;
  final Widget? counter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: card.hasRecitation ? ListenButton(card: card) : null,
            ),
          ),
          ?counter,
          BookmarkButton(card: card),
          CircleIconButton(
            icon: Icons.ios_share,
            tooltip: 'Share',
            onPressed: () =>
                Navigator.of(context).push(ShareScreen.route(card)),
          ),
        ],
      ),
    );
  }
}
