import 'dart:io';

import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Ways a rendered card or its text can leave the app.
abstract interface class ShareGateway {
  /// Opens the system share sheet with a PNG.
  Future<void> shareImage(Uint8List png, {required Rect origin});

  /// Saves a PNG to the photo library. Returns `false` if access is denied.
  Future<bool> saveImage(Uint8List png);

  Future<void> copyText(String text);
}

class PlatformShareGateway implements ShareGateway {
  const PlatformShareGateway();

  static const _fileName = 'sakina_swipe_card';

  @override
  Future<void> shareImage(Uint8List png, {required Rect origin}) async {
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$_fileName.png');
    await file.writeAsBytes(png, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        // Required to anchor the share popover on iPad.
        sharePositionOrigin: origin,
      ),
    );
  }

  @override
  Future<bool> saveImage(Uint8List png) async {
    if (!await Gal.hasPermission() && !await Gal.requestPermission()) {
      return false;
    }
    await Gal.putImageBytes(png, name: _fileName);
    return true;
  }

  @override
  Future<void> copyText(String text) =>
      Clipboard.setData(ClipboardData(text: text));
}
