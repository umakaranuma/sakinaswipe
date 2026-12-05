import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/features/credits/presentation/sources_screen.dart';

/// A short credit under a list of texts, leading to the full sources.
class CreditFooter extends StatelessWidget {
  const CreditFooter({required this.line, super.key});

  final String line;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          Text(line, textAlign: TextAlign.center, style: AppTypography.bodySm),
          TextButton(
            onPressed: () =>
                unawaited(Navigator.of(context).push(SourcesScreen.route())),
            child: const Text('Sources & licences'),
          ),
        ],
      ),
    );
  }
}
