import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_shadows.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/features/audio/presentation/listen_button.dart';
import 'package:sakina_swipe/features/bookmarks/presentation/bookmark_button.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/passage.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/routines/domain/active_routine.dart';
import 'package:sakina_swipe/features/share/presentation/passage_actions.dart';
import 'package:sakina_swipe/features/share/presentation/share_screen.dart';

/// Floating controls for the card currently on screen.
class CardActionBar extends StatelessWidget {
  const CardActionBar({required this.card, this.counter, super.key});

  final ContentCard card;
  final Widget? counter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: AppRadius.pill,
          border: Border.all(color: AppColors.outlineVariant),
          boxShadow: AppShadows.raised,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Row(
            spacing: AppSpacing.xs,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: card.hasRecitation
                      ? ListenButton(card: card)
                      : PillButton(
                          icon: Icons.copy_outlined,
                          label: 'Copy',
                          isTonal: true,
                          onPressed: () => _copy(context),
                        ),
                ),
              ),
              ?counter,
              BookmarkButton(card: card),
              CircleIconButton(
                icon: Icons.ios_share,
                tooltip: 'Share',
                onPressed: () => _share(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The card as it is headed in the feed right now.
  Passage _passage(BuildContext context) {
    final now = context.read<DailyProgressController>().now;
    return card.toPassage(heading: activeRoutineFor(card, now)?.title);
  }

  void _share(BuildContext context) => unawaited(
    Navigator.of(context).push(ShareScreen.route(_passage(context))),
  );

  Future<void> _copy(BuildContext context) =>
      copyPassage(context, _passage(context));
}
