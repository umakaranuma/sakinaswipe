import 'package:flutter/services.dart';

/// Writes into Android's public Downloads folder. Native side:
/// `DownloadsChannel.kt`.
class AndroidDownloads {
  const AndroidDownloads();

  static const channel = MethodChannel('com.fynux.sakina/downloads');

  /// Returns the folder the image was saved in, or `null` if the user declined
  /// storage access.
  Future<String?> saveImage(Uint8List png, {required String fileName}) =>
      channel.invokeMethod<String>('saveImage', {
        'bytes': png,
        'fileName': fileName,
      });
}
