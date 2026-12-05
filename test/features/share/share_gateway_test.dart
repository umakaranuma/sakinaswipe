import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/features/share/data/android_downloads.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  void answer(Future<Object?> Function(MethodCall call) handler) {
    messenger.setMockMethodCallHandler(AndroidDownloads.channel, handler);
    addTearDown(
      () => messenger.setMockMethodCallHandler(AndroidDownloads.channel, null),
    );
  }

  test('sends the image and file name to the platform', () async {
    MethodCall? received;
    answer((call) async {
      received = call;
      return 'Downloads/Sakina Swipe';
    });

    final place = await const AndroidDownloads().saveImage(
      Uint8List.fromList([1, 2, 3]),
      fileName: 'card.png',
    );

    expect(place, 'Downloads/Sakina Swipe');
    expect(received!.method, 'saveImage');
    expect(received!.arguments, {
      'bytes': [1, 2, 3],
      'fileName': 'card.png',
    });
  });

  test('returns null when storage access is declined', () async {
    answer((_) async => null);

    expect(
      await const AndroidDownloads().saveImage(Uint8List(0), fileName: 'a.png'),
      isNull,
    );
  });
}
