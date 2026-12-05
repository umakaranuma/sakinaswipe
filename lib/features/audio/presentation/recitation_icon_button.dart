import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/audio/presentation/recitation_actions.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';

/// Round play/pause button for list rows.
class RecitationIconButton extends StatelessWidget {
  const RecitationIconButton({required this.card, super.key});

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

    return CircleIconButton(
      icon: icon,
      tooltip: tooltip,
      size: 40,
      background: AppColors.primaryContainer,
      onPressed: () => toggleRecitation(context, card),
    );
  }
}
