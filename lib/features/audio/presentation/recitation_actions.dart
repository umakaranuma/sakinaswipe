import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';

/// Toggles playback of [card] and tells the user if that is not possible.
Future<void> toggleRecitation(BuildContext context, ContentCard card) async {
  final result = await context.read<RecitationController>().toggle(card);
  if (!context.mounted) return;

  switch (result) {
    case PlayResult.ok:
      return;
    case PlayResult.unavailable:
      showMessage(context, 'This recitation is not available yet.');
    case PlayResult.failed:
      showMessage(context, 'Could not play audio. Check your connection.');
  }
}
