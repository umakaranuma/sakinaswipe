import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/app/app_dependencies.dart';
import 'package:sakina_swipe/app/sakina_app.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/reader/presentation/card_detail_screen.dart';

import 'support/fakes.dart';
import 'support/test_dependencies.dart';

void main() {
  late AppDependencies dependencies;

  /// Starts the app on a small phone, so layout overflows fail the test.
  Future<void> launch(WidgetTester tester, {bool onboarded = true}) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    dependencies = await testDependencies();
    if (onboarded) await dependencies.settings.completeOnboarding();
    await tester.pumpWidget(SakinaApp(dependencies: dependencies));
    await tester.pumpAndSettle();
  }

  testWidgets('onboarding leads through the paywall to the feed', (
    tester,
  ) async {
    await launch(tester, onboarded: false);
    expect(find.text('What brings you calm today?'), findsOneWidget);

    for (final label in ['Continue', 'Continue', 'Get Started']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(find.text('Carry peace into every day'), findsOneWidget);

    await tester.tap(find.text('Start 7-Day Free Trial'));
    await tester.pumpAndSettle();
    expect(find.text('Purchases are not available yet.'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('For You'), findsOneWidget);
    expect(dependencies.settings.settings.isOnboardingComplete, isTrue);
  });

  testWidgets('swiping, saving and opening the library', (tester) async {
    await launch(tester);
    final total = dependencies.catalog.cards.length;
    expect(find.text('1 / $total'), findsOneWidget);

    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();

    await tester.flingFrom(const Offset(180, 530), const Offset(0, -400), 1500);
    await tester.pumpAndSettle();
    expect(find.text('2 / $total'), findsOneWidget);

    await tester.tap(find.byTooltip('Saved & Adhkar'));
    await tester.pumpAndSettle();
    expect(find.text('1 saved'), findsOneWidget);
  });

  testWidgets('only cards with a recording offer to play it', (tester) async {
    await launch(tester);
    expect(find.text('Listen'), findsOneWidget);

    final silent = dependencies.catalog.cards.firstWhere(
      (card) => !card.hasRecitation,
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(navigator.push(CardDetailScreen.route(silent)));
    await tester.pumpAndSettle();

    expect(find.text('Listen'), findsNothing);
    expect(find.byTooltip('Share'), findsOneWidget);
  });

  testWidgets('a long card hands the swipe over to the deck', (tester) async {
    await launch(tester);
    await dependencies.settings.setTextScale(1.4);
    await tester.pumpAndSettle();

    // The opening cards are all taller than the screen at this text size.
    for (var swipe = 0; swipe < 40; swipe++) {
      if (find.textContaining(RegExp(r'^4 / ')).evaluate().isNotEmpty) break;
      await tester.drag(
        find.byType(PageView),
        const Offset(0, -400),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
    }

    expect(find.textContaining(RegExp(r'^4 / ')), findsOneWidget);
  });

  testWidgets('a routine records progress and advances', (tester) async {
    await launch(tester);
    await tester.tap(find.byTooltip('Saved & Adhkar'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Morning Adhkar · ~'));
    await tester.pumpAndSettle();

    final first = dependencies.catalog.forRoutine(RoutineKind.morning).first;
    await tester.tap(find.text('0/${first.repeatCount}'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.textContaining('1 of '), findsOneWidget);
    expect(find.textContaining(RegExp(r'^2 / ')), findsOneWidget);
  });

  testWidgets('a card can be shared and downloaded', (tester) async {
    await launch(tester);
    final gateway = dependencies.shareGateway as FakeShareGateway;
    final card = dependencies.catalog.cards.first;
    await tester.tap(find.byTooltip('Share'));
    await tester.pumpAndSettle();

    /// Rendering the PNG is real asynchronous work.
    Future<void> export(String label) async {
      await tester.runAsync(() async {
        await tester.tap(find.text(label));
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await tester.pumpAndSettle();
    }

    await export('Download');
    expect(find.text('Saved to Downloads/Sakina Swipe.'), findsOneWidget);
    expect(gateway.saved.single, startsWith('sakina_${card.id}_'));
    // The message briefly covers the buttons.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await export('Share Image');
    expect(gateway.shared.single, startsWith('sakina_${card.id}_'));

    await export('Share Text');
    expect(gateway.sharedTexts.single, contains(card.reference));
    expect(gateway.sharedTexts.single, endsWith('Shared from Sakina Swipe'));
  });

  testWidgets('the home header leads to today\'s prayers', (tester) async {
    await launch(tester);

    await tester.tap(find.textContaining('Next: Dhuhr'));
    await tester.pumpAndSettle();

    expect(find.text('0 of 5 prayed'), findsOneWidget);
  });

  testWidgets('share screen and settings fit a small phone', (tester) async {
    await launch(tester);

    await tester.tap(find.byTooltip('Share'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Emerald Night'));
    await tester.tap(find.text('Copy Text'));
    await tester.pumpAndSettle();
    expect(find.text('Copied.'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
  });

  testWidgets('settings lists downloads, and can delete them', (tester) async {
    await launch(tester);
    final total = dependencies.downloads.available.length;
    expect(total, greaterThan(0));

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Downloaded audio'), 300);
    await tester.tap(find.text('Downloaded audio'));
    await tester.pumpAndSettle();
    expect(find.text('0 of $total recitations'), findsOneWidget);

    // Tall enough to keep the summary and the first rows on screen together.
    tester.view.physicalSize = const Size(360, 900);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Download').first);
    await tester.pumpAndSettle();
    expect(find.text('1 of $total recitations'), findsOneWidget);
    expect(find.textContaining('200 KB'), findsWidgets);

    await tester.tap(find.byTooltip('Delete all downloads'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete all'));
    await tester.pumpAndSettle();
    expect(find.text('0 of $total recitations'), findsOneWidget);
  });

  testWidgets('prayers can be ticked off, and one of your own added', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.byTooltip('Saved & Adhkar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prayers'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 5 prayed'), findsOneWidget);

    await tester.tap(find.byTooltip('Mark Dhuhr as prayed'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 5 prayed'), findsOneWidget);

    final list = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Customise my prayers'),
      200,
      scrollable: list,
    );
    await tester.tap(find.text('Customise my prayers'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Add your own'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Add your own'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ishraq');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(dependencies.prayers.tracked, hasLength(6));
    expect(find.text('Ishraq'), findsOneWidget);
  });

  testWidgets('a finished After Prayer routine starts over', (tester) async {
    await launch(tester);
    final progress = dependencies.dailyProgress;
    for (final card in dependencies.catalog.forRoutine(
      RoutineKind.afterPrayer,
    )) {
      for (var i = 0; i < card.repeatCount; i++) {
        await progress.increment(card, RoutineKind.afterPrayer);
      }
    }

    await tester.tap(find.byTooltip('Saved & Adhkar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Routines'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Again'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Again'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Again'));
    await tester.pumpAndSettle();

    expect(progress.summaryOf(RoutineKind.afterPrayer).completedCount, 0);
  });
}
