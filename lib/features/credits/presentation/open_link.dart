import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/credits/data/link_opener.dart';

/// Opens [url] outside the app, and says so when nothing on the device can.
Future<void> openLink(BuildContext context, String url) async {
  final opened = await context.read<LinkOpener>().open(url);
  if (!opened && context.mounted) showMessage(context, 'Could not open $url');
}
