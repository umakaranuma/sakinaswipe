import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/audio/presentation/recitation_actions.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';

class ListenButton extends StatelessWidget {
  const ListenButton({required this.card, super.key});

  final ContentCard card;

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<RecitationController>();
    final remaining = audio.remainingOf(card);
    final (icon, verb) = switch (audio.statusOf(card)) {
      PlaybackStatus.idle => (Icons.play_arrow, 'Listen'),
      PlaybackStatus.loading => (Icons.hourglass_empty, 'Loading'),
      PlaybackStatus.playing => (Icons.pause, 'Pause'),
      PlaybackStatus.paused => (Icons.play_arrow, 'Resume'),
    };

    return PillButton(
      icon: icon,
      isBusy: audio.statusOf(card) == PlaybackStatus.loading,
      label: remaining == null ? verb : '$verb · ${_format(remaining)}',
      onPressed: () => toggleRecitation(context, card),
    );
  }

  static String _format(Duration duration) {
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '${duration.inMinutes}:$seconds';
  }
}
