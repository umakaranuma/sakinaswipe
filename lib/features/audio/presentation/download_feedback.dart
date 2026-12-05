import 'package:flutter/widgets.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/audio/application/downloads_controller.dart';

/// Waits for a download and tells the user if it did not fully succeed.
Future<void> reportDownload(
  BuildContext context,
  Future<DownloadResult> download,
) async {
  final result = await download;
  if (!context.mounted) return;

  switch (result) {
    case DownloadResult.ok:
      return;
    case DownloadResult.unavailable:
      showMessage(context, 'Some recitations are not available yet.');
    case DownloadResult.failed:
      showMessage(context, 'Download stopped. Check your connection.');
  }
}
