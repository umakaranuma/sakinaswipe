import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/disc_tile.dart';
import 'package:sakina_swipe/features/credits/domain/source_credits.dart';
import 'package:sakina_swipe/features/credits/presentation/licences_screen.dart';
import 'package:sakina_swipe/features/credits/presentation/open_link.dart';
import 'package:sakina_swipe/features/credits/presentation/widgets/intro_banner.dart';
import 'package:sakina_swipe/features/credits/presentation/widgets/source_card.dart';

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
            const IntroBanner(
              title: 'Where your reading comes from',
              message:
                  'The Quran, the duas and the recitations, with the terms '
                  'they are shared under.',
            ),
            const SizedBox(height: AppSpacing.md),
            for (final credit in sourceCredits) ...[
              SourceCard(
                credit: credit,
                onOpen: (link) => unawaited(openLink(context, link.url)),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            DiscTile(
              leading: const TintedDisc(child: Icon(Icons.code)),
              title: 'Software licences',
              subtitle: 'Fonts and open-source libraries',
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(LicencesScreen.route()),
            ),
          ],
        ),
      ),
    );
  }
}
