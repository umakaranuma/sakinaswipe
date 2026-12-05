import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/content/domain/passage.dart';
import 'package:sakina_swipe/features/share/data/share_gateway.dart';
import 'package:sakina_swipe/features/share/presentation/share_screen.dart';

/// Puts the passage on the clipboard and says so.
Future<void> copyPassage(BuildContext context, Passage passage) async {
  await context.read<ShareGateway>().copyText(passage.shareText);
  if (!context.mounted) return;
  showMessage(context, 'Copied.');
}

/// Copy and share buttons for a passage listed among others.
class PassageActions extends StatelessWidget {
  const PassageActions({required this.passage, required this.color, super.key});

  final Passage passage;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _button(
          Icons.copy_outlined,
          'Copy',
          () => unawaited(copyPassage(context, passage)),
        ),
        _button(
          Icons.ios_share,
          'Share',
          () =>
              unawaited(Navigator.of(context).push(ShareScreen.route(passage))),
        ),
      ],
    );
  }

  Widget _button(IconData icon, String tooltip, VoidCallback onPressed) =>
      IconButton(
        icon: Icon(icon),
        tooltip: tooltip,
        iconSize: 18,
        color: color,
        visualDensity: VisualDensity.compact,
        onPressed: onPressed,
      );
}
