import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/utils/formats.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/audio/application/downloads_controller.dart';
import 'package:sakina_swipe/features/audio/presentation/download_feedback.dart';

/// How much audio is stored, with a button to fetch the rest.
class DownloadsSummary extends StatelessWidget {
  const DownloadsSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final downloads = context.watch<DownloadsController>();
    final total = downloads.available.length;
    final saved = downloads.downloaded.length;

    return SurfaceCard(
      child: Column(
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$saved of $total recitations',
                      style: AppTypography.titleSm,
                    ),
                    Text(
                      '${formatBytes(downloads.totalBytes)} on this device',
                      style: AppTypography.bodySm,
                    ),
                  ],
                ),
              ),
              if (downloads.isDownloading)
                PillButton(
                  label: 'Stop',
                  icon: Icons.stop,
                  isTonal: true,
                  onPressed: downloads.stopDownloading,
                )
              else if (saved < total)
                PillButton(
                  label: 'Download all',
                  icon: Icons.download,
                  onPressed: () =>
                      reportDownload(context, downloads.downloadAll()),
                ),
            ],
          ),
          LinearProgressIndicator(
            value: total == 0 ? 0 : saved / total,
            color: AppColors.secondary,
            backgroundColor: AppColors.surfaceContainerLow,
            borderRadius: AppRadius.pill,
          ),
        ],
      ),
    );
  }
}
