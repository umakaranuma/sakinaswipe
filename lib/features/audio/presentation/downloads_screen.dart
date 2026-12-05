import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/audio/application/downloads_controller.dart';
import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/audio/presentation/widgets/download_tile.dart';
import 'package:sakina_swipe/features/audio/presentation/widgets/downloads_summary.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';

/// The recitations on this device, and those that can still be downloaded.
class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const DownloadsScreen());

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<DownloadsController>().refresh());
  }

  @override
  Widget build(BuildContext context) {
    final downloads = context.watch<DownloadsController>();
    final audio = context.read<RecitationController>();
    final saved = downloads.downloaded;
    final remaining = downloads.notDownloaded;

    // Leaving the list also leaves its play buttons, so stop the sound.
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) unawaited(audio.stop());
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Downloaded audio'),
          actions: [
            if (saved.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.delete_sweep_outlined),
                tooltip: 'Delete all downloads',
                onPressed: _removeAll,
              ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const DownloadsSummary(),
              SectionHeader(
                title: 'On this device',
                trailing: '${saved.length} saved',
              ),
              if (saved.isEmpty)
                const Text(
                  'Nothing saved yet. Recitations you play or download are '
                  'kept here and work offline.',
                  style: AppTypography.bodyMd,
                ),
              ..._tiles(saved),
              if (remaining.isNotEmpty) ...[
                SectionHeader(
                  title: 'Available to download',
                  trailing: '${remaining.length} left',
                ),
                ..._tiles(remaining),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _tiles(List<ContentCard> cards) => [
    for (final card in cards)
      Padding(
        key: ValueKey(card.id),
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: DownloadTile(card: card),
      ),
  ];

  Future<void> _removeAll() async {
    final confirmed = await confirmAction(
      context,
      title: 'Delete all downloads?',
      message: 'Recitations will download again the next time you play them.',
      confirmLabel: 'Delete all',
    );
    if (!confirmed || !mounted) return;
    await context.read<DownloadsController>().removeAll();
    if (!mounted) return;
    showMessage(context, 'Downloaded audio cleared.');
  }
}
