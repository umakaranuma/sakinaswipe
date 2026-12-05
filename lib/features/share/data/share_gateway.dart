import 'dart:io';

import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sakina_swipe/features/share/data/android_downloads.dart';
import 'package:share_plus/share_plus.dart';

/// Ways a rendered card or its text can leave the app.
///
/// `origin` is the area of the screen the request came from; iPad needs it to
/// place the share sheet.
abstract interface class ShareGateway {
  /// Opens the system share sheet with a PNG called [name].
  Future<void> shareImage(
    Uint8List png, {
    required String name,
    required Rect origin,
  });

  /// Opens the system share sheet with plain text.
  Future<void> shareText(String text, {required Rect origin});

  /// Saves a PNG called [name] on the device: in Downloads on Android, in
  /// Photos on iOS.
  ///
  /// Returns where it went, in words for the user, or `null` if access was
  /// declined.
  Future<String?> saveImage(Uint8List png, {required String name});

  Future<void> copyText(String text);
}

class PlatformShareGateway implements ShareGateway {
  const PlatformShareGateway({this._downloads = const AndroidDownloads()});

  final AndroidDownloads _downloads;

  @override
  Future<void> shareImage(
    Uint8List png, {
    required String name,
    required Rect origin,
  }) async {
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$name.png');
    await file.writeAsBytes(png, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        sharePositionOrigin: origin,
      ),
    );
  }

  @override
  Future<void> shareText(String text, {required Rect origin}) async {
    await SharePlus.instance.share(
      ShareParams(text: text, sharePositionOrigin: origin),
    );
  }

  @override
  Future<String?> saveImage(Uint8List png, {required String name}) async {
    if (Platform.isAndroid) {
      return _downloads.saveImage(png, fileName: '$name.png');
    }
    if (!await Gal.hasPermission() && !await Gal.requestPermission()) {
      return null;
    }
    await Gal.putImageBytes(png, name: name);
    return 'Photos';
  }

  @override
  Future<void> copyText(String text) =>
      Clipboard.setData(ClipboardData(text: text));
}
