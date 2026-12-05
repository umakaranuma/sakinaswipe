import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/audio/presentation/recitation_actions.dart';
import 'package:sakina_swipe/features/bookmarks/presentation/bookmark_button.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/reader/presentation/card_detail_screen.dart';

class SavedCardTile extends StatelessWidget {
  const SavedCardTile({required this.card, super.key});

  final ContentCard card;

  @override
  Widget build(BuildContext context) {
    final status = context.select<RecitationController, PlaybackStatus>(
      (audio) => audio.statusOf(card),
    );
    final (icon, tooltip) = switch (status) {
      PlaybackStatus.idle ||
      PlaybackStatus.paused => (Icons.play_arrow, 'Listen'),
      PlaybackStatus.loading => (Icons.hourglass_empty, 'Cancel'),
      PlaybackStatus.playing => (Icons.pause, 'Pause'),
    };

    return SurfaceCard(
      onTap: () => Navigator.of(context).push(CardDetailScreen.route(card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Row(
            spacing: AppSpacing.xs,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xxs,
                  children: [
                    TagLabel(label: card.reference),
                    Text(card.title, style: AppTypography.titleSm),
                  ],
                ),
              ),
              if (card.hasRecitation)
                CircleIconButton(
                  icon: icon,
                  tooltip: tooltip,
                  size: 40,
                  background: AppColors.primaryContainer,
                  onPressed: () => toggleRecitation(context, card),
                ),
              BookmarkButton(card: card),
            ],
          ),
          Text(
            card.translation,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodyMd,
          ),
        ],
      ),
    );
  }
}
