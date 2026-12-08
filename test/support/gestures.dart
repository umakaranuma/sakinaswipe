import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Scrolls to something and taps it.
Future<void> reveal(
  WidgetTester tester,
  Finder finder, {
  Finder? within,
}) async {
  final page = within == null
      ? find.byType(Scrollable)
      : find.descendant(of: within, matching: find.byType(Scrollable));
  await tester.scrollUntilVisible(finder, 200, scrollable: page.first);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
