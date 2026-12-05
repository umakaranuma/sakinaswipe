import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/credits/data/link_opener.dart';
import 'package:sakina_swipe/features/credits/domain/source_credit.dart';
import 'package:sakina_swipe/features/credits/domain/source_credits.dart';

/// Where the Quran, the duas and the recitations come from.
class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const SourcesScreen());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sources & credits')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            for (final credit in sourceCredits) ...[
              SectionHeader(title: credit.title),
              _card(context, credit),
            ],
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context, SourceCredit credit) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(credit.notice, style: AppTypography.bodyMd),
          for (final url in credit.links)
            TextButton.icon(
              onPressed: () => unawaited(_open(context, url)),
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: Text(url),
            ),
        ],
      ),
    );
  }

  Future<void> _open(BuildContext context, String url) async {
    final opened = await context.read<LinkOpener>().open(url);
    if (!opened && context.mounted) showMessage(context, 'Could not open $url');
  }
}
