import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/app/app_dependencies.dart';
import 'package:sakina_swipe/app/sakina_app.dart';
import 'package:sakina_swipe/core/config/app_config.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/duas/presentation/chapter_screen.dart';
import 'package:sakina_swipe/features/duas/presentation/widgets/dua_entry_panel.dart';
import 'package:sakina_swipe/features/feed/domain/feed_filter.dart';
import 'package:sakina_swipe/features/library/presentation/widgets/daily_routines_tab.dart';
import 'package:sakina_swipe/features/library/presentation/widgets/prayers_tab.dart';
import 'package:sakina_swipe/features/quran/domain/verse.dart';
import 'package:sakina_swipe/features/reader/presentation/card_detail_screen.dart';
import 'package:sakina_swipe/features/share/presentation/widgets/share_canvas.dart';

import 'support/fakes.dart';
import 'support/gestures.dart';
import 'support/test_dependencies.dart';

void main() {
  late AppDependencies dependencies;

  /// Starts the app on a small phone, so layout overflows fail the test.
  Future<void> launch(
    WidgetTester tester, {
    bool onboarded = true,
    TestBilling? billing,
    FakeAuthService? accounts,
  }) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    dependencies = await testDependencies(billing: billing, accounts: accounts);
    if (onboarded) await dependencies.settings.completeOnboarding();
    await tester.pumpWidget(SakinaApp(dependencies: dependencies));
    await tester.pumpAndSettle();
  }

  /// The card the feed opens on today.
  ContentCard openingCard() => FeedFilter.forYou
      .apply(dependencies.catalog, day: dependencies.dailyProgress.now)
      .first;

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
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    Future<void> open({required bool recorded}) async {
      final card = dependencies.catalog.cards.firstWhere(
        (card) => card.hasRecitation == recorded,
      );
      unawaited(navigator.push(CardDetailScreen.route(card)));
      await tester.pumpAndSettle();
    }

    await open(recorded: true);
    expect(find.text('Listen'), findsOneWidget);
    navigator.pop();
    await tester.pumpAndSettle();

    await open(recorded: false);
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

  testWidgets('the tasbih counts and starts over', (tester) async {
    await launch(tester);
    await tester.tap(find.byTooltip('Saved & Adhkar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Routines'));
    await tester.pumpAndSettle();
    await reveal(
      tester,
      find.text('Tasbih counter'),
      within: find.byType(DailyRoutinesTab),
    );

    await tester.tap(find.text('Tap to count'));
    await tester.tap(find.text('Tap to count'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(dependencies.history.days.values.single.recitations, 2);

    await tester.tap(find.byTooltip('Start over'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Start over'));
    await tester.pumpAndSettle();
    expect(find.text('0 rounds of 33'), findsOneWidget);
  });

  testWidgets('a card can be shared and downloaded', (tester) async {
    await launch(tester);
    final gateway = dependencies.shareGateway as FakeShareGateway;
    final card = openingCard();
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

  Future<void> openBooks(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Quran & Duas'));
    await tester.pumpAndSettle();
  }

  testWidgets('a surah can be found, read, shared and returned to', (
    tester,
  ) async {
    await launch(tester);
    await openBooks(tester);
    expect(find.text('Al-Faatiha'), findsOneWidget);
    expect(find.text('Continue reading'), findsNothing);

    await tester.enterText(find.byType(TextField), 'ikhlas');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Al-Ikhlaas'));
    await tester.pumpAndSettle();
    expect(find.text('112:1'), findsOneWidget);

    await tester.tap(find.byTooltip('Share').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy Text'));
    await tester.pumpAndSettle();
    final gateway = dependencies.shareGateway as FakeShareGateway;
    expect(gateway.copied.single, contains('Quran 112:1 · Tanzil.net'));

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Al-Ikhlaas 112:1'), findsOneWidget);
  });

  testWidgets('a long surah opens at any verse and remembers it', (
    tester,
  ) async {
    await launch(tester);
    await openBooks(tester);
    await tester.enterText(find.byType(TextField), '2:255');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go to verse 2:255'));
    await tester.pumpAndSettle();

    expect(find.text('2:255'), findsOneWidget);
    expect(dependencies.readingPosition.lastRead, const VerseRef(2, 255));

    await tester.tap(find.byTooltip('Go to verse'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '100');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();

    expect(find.text('2:100'), findsOneWidget);
    expect(dependencies.readingPosition.lastRead, const VerseRef(2, 100));
  });

  testWidgets('juz and reading settings are at hand', (tester) async {
    await launch(tester);
    await openBooks(tester);
    await tester.tap(find.text('Juz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Juz 2'));
    await tester.pumpAndSettle();
    expect(find.text('2:142'), findsOneWidget);

    await tester.tap(find.byTooltip('Reading settings'));
    await tester.pumpAndSettle();
    expect(find.text('English translation'), findsOneWidget);
  });

  testWidgets('the dua book can be searched and a dua copied', (tester) async {
    await launch(tester);
    await openBooks(tester);
    await tester.tap(find.text('All Duas'));
    await tester.pumpAndSettle();

    final chapter = loadBundledDuaBook().chapter(96);
    await tester.enterText(find.byType(TextField), '${chapter.number}');
    await tester.pumpAndSettle();
    await tester.tap(find.text(chapter.title));
    await tester.pumpAndSettle();
    expect(find.text('Chapter ${chapter.number}'), findsOneWidget);

    final copy = find.byTooltip('Copy').first;
    await tester.ensureVisible(copy);
    await tester.pumpAndSettle();
    await tester.tap(copy);
    await tester.pumpAndSettle();
    final gateway = dependencies.shareGateway as FakeShareGateway;
    expect(gateway.copied.single, contains('OpenDua, CC BY 4.0'));
  });

  testWidgets('every kind of book item fits a small phone', (tester) async {
    await launch(tester);
    await openBooks(tester);
    final book = loadBundledDuaBook();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    // Chapters with notes, alternatives, speakers, repeats and gaps.
    for (final id in _unusualEntries) {
      final chapter = book.chapters.firstWhere(
        (c) => c.entries.any((entry) => entry.id == id),
      );
      unawaited(navigator.push(ChapterScreen.route(book, chapter.number)));
      await tester.pumpAndSettle();
      final panel = find.byWidgetPredicate(
        (w) => w is DuaEntryPanel && w.entry.id == id,
      );
      await tester.scrollUntilVisible(
        panel,
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('sources are credited and linked', (tester) async {
    await launch(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Sources & credits'), 300);
    await tester.ensureVisible(find.text('Sources & credits'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sources & credits'));
    await tester.pumpAndSettle();

    // The exact wording the licences ask for is one tap away.
    expect(find.textContaining('Copyright (C)'), findsNothing);
    await tester.tap(find.text('Full credit').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Copyright (C)'), findsOneWidget);

    // The expanded credit is selectable text, which scrolls on its own.
    final page = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Tanzil website'),
      200,
      scrollable: page,
    );
    await tester.ensureVisible(find.text('Tanzil website'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tanzil website'));
    await tester.pumpAndSettle();

    final opener = dependencies.linkOpener as FakeLinkOpener;
    expect(opener.opened, ['https://tanzil.net']);

    // Every credit lays out on a small phone, down to the last tile.
    await tester.scrollUntilVisible(
      find.text('Software licences'),
      300,
      scrollable: page,
    );
    await tester.ensureVisible(find.text('Software licences'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Software licences'));
    await tester.pumpAndSettle();
    expect(find.text('Search fonts and libraries'), findsOneWidget);
  });

  testWidgets('licences are listed, searched and read', (tester) async {
    await launch(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Licences'), 300);
    await tester.ensureVisible(find.text('Licences'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Licences'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Nothing matches your search.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'PROV');
    await tester.pumpAndSettle();
    expect(find.text('Fonts'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('2 licences'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('2 licences'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2 licences'));
    await tester.pumpAndSettle();

    expect(find.text('Licence 1 of 2'), findsOneWidget);
    expect(find.text('Provider terms.'), findsOneWidget);
  });

  testWidgets('the privacy policy and terms open from Settings', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await reveal(tester, find.text('Privacy policy'));
    await reveal(tester, find.text('Terms of use'));

    final opener = dependencies.linkOpener as FakeLinkOpener;
    expect(opener.opened, [AppConfig.privacyPolicyUrl, AppConfig.termsUrl]);
  });

  testWidgets('the paywall links to the terms and the privacy policy', (
    tester,
  ) async {
    await launch(tester, billing: localTestBilling);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Unlock Sakina Pro'));

    await tester.tap(find.text('Terms'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy'));
    await tester.pumpAndSettle();

    final opener = dependencies.linkOpener as FakeLinkOpener;
    expect(opener.opened, [AppConfig.termsUrl, AppConfig.privacyPolicyUrl]);
  });

  testWidgets('the paywall has one restore button, which says what it found', (
    tester,
  ) async {
    await launch(tester, billing: localTestBilling);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Unlock Sakina Pro'));

    expect(find.text('Restore purchases'), findsOneWidget);
    await tester.tap(find.text('Restore purchases'));
    await tester.pumpAndSettle();

    expect(find.text('No previous purchase found.'), findsOneWidget);
  });

  /// Buys Pro from the paywall that is open.
  Future<void> pay(
    WidgetTester tester, {
    String how = 'Pay successfully',
  }) async {
    await tester.tap(find.text('Start 7-Day Free Trial'));
    // The button spins behind the checkout, so the screen never settles.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text(how));
    await tester.pumpAndSettle();
  }

  testWidgets('a Pro theme is bought in the test checkout, and lost again', (
    tester,
  ) async {
    await launch(tester, billing: localTestBilling);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    final semantics = tester.ensureSemantics();
    await tester.scrollUntilVisible(
      find.text('Unlock Sakina Pro'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester.getSemantics(find.text('Unlock Sakina Pro')).label,
      isNot(contains('No money is charged')),
    );
    semantics.dispose();
    await reveal(tester, find.text('Text & themes'));
    await tester.ensureVisible(find.text('Warm Sand'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Warm Sand'));
    await tester.pumpAndSettle();

    expect(find.text('Carry peace into every day'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('No money is charged'),
      150,
      scrollable: find.byType(Scrollable).first,
    );

    await pay(tester, how: 'Decline the card');
    expect(find.textContaining('did not go through'), findsOneWidget);
    expect(dependencies.pro.isPro, isFalse);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await pay(tester);
    expect(dependencies.pro.isPro, isTrue);
    expect(find.text('Settings'), findsOneWidget);
    expect(dependencies.settings.settings.readingTheme, ReadingTheme.warmSand);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Close the reading sheet to get back to the list.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    // The Pro rows are above where the list was left.
    await tester.scrollUntilVisible(
      find.text('End test subscription'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('End test subscription'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('End test subscription'));
    await tester.pumpAndSettle();
    expect(dependencies.pro.isPro, isFalse);
    expect(dependencies.settings.settings.readingTheme, ReadingTheme.parchment);
  });

  testWidgets('removing the watermark needs Pro', (tester) async {
    await launch(tester, billing: localTestBilling);
    await tester.tap(find.byTooltip('Share'));
    await tester.pumpAndSettle();
    Finder onImage(String text) => find.descendant(
      of: find.byType(ShareCanvas),
      matching: find.text(text),
    );
    expect(onImage('Sakina Swipe'), findsOneWidget);

    await tester.tap(find.text('Remove watermark'));
    await tester.pumpAndSettle();
    await pay(tester);
    expect(onImage('Sakina Swipe'), findsNothing);
    // The credit of the text stays on the image.
    expect(onImage(openingCard().citation), findsOneWidget);
  });

  testWidgets('streaks open for Pro and show what was done', (tester) async {
    await launch(tester, billing: localTestBilling);
    await dependencies.prayers.togglePrayed(dependencies.prayers.tracked.first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Next:'));
    await tester.pumpAndSettle();

    await reveal(
      tester,
      find.text('Streaks & history'),
      within: find.byType(PrayersTab),
    );
    await pay(tester);

    expect(find.text('1-day streak'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Today'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('1 of 5 prayed'), findsOneWidget);
  });
}

/// A narration, a repeat group, two speakers and a text with a gap.
const _unusualEntries = [
  'entry-000149',
  'entry-000236',
  'entry-000188',
  'entry-000162',
];
