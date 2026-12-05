import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a web address outside the app.
abstract interface class LinkOpener {
  /// Returns false when nothing on the device could open it.
  Future<bool> open(String url);
}

class ExternalLinkOpener implements LinkOpener {
  const ExternalLinkOpener();

  @override
  Future<bool> open(String url) async {
    try {
      return await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      return false;
    }
  }
}
