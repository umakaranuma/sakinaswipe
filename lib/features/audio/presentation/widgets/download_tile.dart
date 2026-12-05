import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/utils/formats.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/audio/application/downloads_controller.dart';
import 'package:sakina_swipe/features/audio/presentation/download_feedback.dart';
import 'package:sakina_swipe/features/audio/presentation/recitation_icon_button.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/reader/presentation/card_detail_screen.dart';

/// One recitation: play it, and download it or delete the local copy.
class DownloadTile extends StatelessWidget {
  const DownloadTile({required this.card, super.key});

  final ContentCard card;

  @override
  Widget build(BuildContext context) {
    final downloads = context.watch<DownloadsController>();
    final size = downloads.sizeOf(card);
    final isArriving = downloads.isDownloadingCard(card);

    final details = switch ((size, isArriving)) {
      (final bytes?, _) => '${card.reference} · ${formatBytes(bytes)}',
      (null, true) => '${card.reference} · Downloading…',
      (null, false) => card.reference,
    };

    return SurfaceCard(
      onTap: () => Navigator.of(context).push(CardDetailScreen.route(card)),
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          RecitationIconButton(card: card),
          const SizedBox(width: AppSpacing.xxs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(card.title, style: AppTypography.titleSm),
                Text(details, style: AppTypography.bodySm),
              ],
            ),
          ),
          if (size != null)
            CircleIconButton(
              icon: Icons.delete_outline,
              tooltip: 'Delete download',
              size: 40,
              onPressed: () => _remove(context),
            )
          else if (isArriving)
            const SizedBox.square(
              dimension: 40,
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.sm),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            CircleIconButton(
              icon: Icons.download_outlined,
              tooltip: 'Download',
              size: 40,
              onPressed: downloads.isDownloading
                  ? null
                  : () => reportDownload(context, downloads.download(card)),
            ),
        ],
      ),
    );
  }

  Future<void> _remove(BuildContext context) async {
    await context.read<DownloadsController>().remove(card);
    if (!context.mounted) return;
    showMessage(context, 'Removed from this device.');
  }
}
