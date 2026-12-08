import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/app/app_dependencies.dart';
import 'package:sakina_swipe/app/sakina_app.dart';
import 'package:sakina_swipe/features/auth/data/auth_service.dart';
import 'package:sakina_swipe/features/auth/domain/auth_problem.dart';

import '../../support/fake_cloud_store.dart';
import '../../support/fakes.dart';
import '../../support/gestures.dart';
import '../../support/test_dependencies.dart';

void main() {
  late FakeAuthService accounts;
  late AppDependencies dependencies;

  /// Opens the paywall from Settings, with nobody signed in.
  Future<void> openPaywall(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    accounts = FakeAuthService();
    dependencies = await testDependencies(
      billing: localTestBilling,
      accounts: accounts,
    );
    await dependencies.settings.completeOnboarding();
    await tester.pumpWidget(SakinaApp(dependencies: dependencies));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Unlock Sakina Pro'));
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    await tester.enterText(find.widgetWithText(TextField, label), text);
    await tester.pump();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> tapSignIn(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
  }

  /// From the sign-in screen: email, code, password.
  Future<void> completeCodeFlow(
    WidgetTester tester, {
    required String button,
    String code = FakeAuthService.code,
  }) async {
    await type(tester, 'Email', 'New.Reader@test.dev');
    await tapText(tester, 'Send code');
    await type(tester, 'Code', code);
    await tapText(tester, 'Verify');
    if (find.text('Choose a password').evaluate().isEmpty &&
        find.text('Choose a new password').evaluate().isEmpty) {
      return;
    }
    await type(
      tester,
      button == 'Create account' ? 'Password' : 'New password',
      'Sakina2026',
    );
    await type(tester, 'Repeat the password', 'Sakina2026');
    await tapText(tester, button);
  }

  testWidgets('buying asks to sign in first', (tester) async {
    await openPaywall(tester);

    expect(find.text('Sign in to continue'), findsOneWidget);
    expect(find.text('Start 7-Day Free Trial'), findsNothing);
    await tapText(tester, 'Sign in to continue');
    expect(find.text('Sign in'), findsWidgets);
  });

  testWidgets('a new account: email, code, then a password', (tester) async {
    await openPaywall(tester);
    await tapText(tester, 'Sign in to continue');
    await tapText(tester, 'Create an account');

    await completeCodeFlow(tester, button: 'Create account');

    expect(accounts.sentCodes, [('new.reader@test.dev', CodePurpose.signUp)]);
    expect(accounts.passwords, {'new.reader@test.dev': 'Sakina2026'});
    // Back on the paywall, where the user can now buy.
    expect(find.text('Start 7-Day Free Trial'), findsOneWidget);
    expect(dependencies.auth.isSignedIn, isTrue);
  });

  testWidgets('a wrong code is refused and the password step stays shut', (
    tester,
  ) async {
    await openPaywall(tester);
    await tapText(tester, 'Sign in to continue');
    await tapText(tester, 'Create an account');

    await completeCodeFlow(tester, button: 'Create account', code: '000000');

    expect(find.text('That code is wrong or has expired.'), findsOneWidget);
    expect(find.text('Choose a password'), findsNothing);
    expect(dependencies.auth.isSignedIn, isFalse);
  });

  testWidgets('leaving before choosing a password signs the user out', (
    tester,
  ) async {
    await openPaywall(tester);
    await tapText(tester, 'Sign in to continue');
    await tapText(tester, 'Create an account');
    await type(tester, 'Email', 'half@test.dev');
    await tapText(tester, 'Send code');
    await type(tester, 'Code', FakeAuthService.code);
    await tapText(tester, 'Verify');
    expect(dependencies.auth.isSignedIn, isTrue);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(dependencies.auth.isSignedIn, isFalse);
    expect(accounts.passwords, isEmpty);
  });

  testWidgets('a weak password is not sent', (tester) async {
    await openPaywall(tester);
    await tapText(tester, 'Sign in to continue');
    await tapText(tester, 'Create an account');
    await type(tester, 'Email', 'new@test.dev');
    await tapText(tester, 'Send code');
    await type(tester, 'Code', FakeAuthService.code);
    await tapText(tester, 'Verify');

    await type(tester, 'Password', 'short');
    await type(tester, 'Repeat the password', 'short');
    await tapText(tester, 'Create account');

    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(accounts.passwords, isEmpty);
  });

  testWidgets('a forgotten password is reset with an emailed code', (
    tester,
  ) async {
    await openPaywall(tester);
    accounts.passwords['new.reader@test.dev'] = 'OldPassword1';
    await tapText(tester, 'Sign in to continue');
    await tapText(tester, 'Forgot password?');

    await completeCodeFlow(tester, button: 'Save new password');

    expect(accounts.sentCodes, [
      ('new.reader@test.dev', CodePurpose.resetPassword),
    ]);
    expect(accounts.passwords['new.reader@test.dev'], 'Sakina2026');
    expect(find.text('Start 7-Day Free Trial'), findsOneWidget);
  });

  testWidgets('signing in needs the right password', (tester) async {
    await openPaywall(tester);
    accounts.passwords['reader@test.dev'] = 'Sakina2026';
    await tapText(tester, 'Sign in to continue');

    await type(tester, 'Email', 'reader@test.dev');
    await type(tester, 'Password', 'wrong-password');
    await tapSignIn(tester);
    expect(find.text('The email or password is not right.'), findsOneWidget);

    await type(tester, 'Password', 'Sakina2026');
    await tapSignIn(tester);
    expect(find.text('Start 7-Day Free Trial'), findsOneWidget);
  });

  testWidgets('a failed step says why', (tester) async {
    await openPaywall(tester);
    await tapText(tester, 'Sign in to continue');
    await tapText(tester, 'Create an account');
    accounts.failNext = AuthProblem.tooManyRequests;

    await type(tester, 'Email', 'new@test.dev');
    await tapText(tester, 'Send code');

    expect(find.textContaining('Too many attempts'), findsOneWidget);
    expect(find.text('Check your email'), findsNothing);
  });

  testWidgets('Settings shows the account, signs out and deletes it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    accounts = FakeAuthService(signedIn: FakeAuthService.defaultAccount);
    final cloud = FakeCloudStore();
    dependencies = await testDependencies(accounts: accounts, cloud: cloud);
    await dependencies.settings.completeOnboarding();
    await dependencies.bookmarks.toggle('a');
    await tester.pumpWidget(SakinaApp(dependencies: dependencies));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('reader@test.dev'), findsOneWidget);

    await reveal(tester, find.text('Sign out'));
    // Nothing happens until the sheet is answered.
    expect(dependencies.auth.isSignedIn, isTrue);
    await tapText(tester, 'Yes, sign out');
    expect(dependencies.auth.isSignedIn, isFalse);
    // Saved to the account before it left the phone.
    expect(cloud.rows('bookmarks', 'user-1').single['card_ids'], ['a']);
    expect(dependencies.bookmarks.ids, isEmpty);
    await tester.scrollUntilVisible(
      find.text('Sign in or create an account'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Sign in or create an account'), findsOneWidget);

    accounts = FakeAuthService(signedIn: FakeAuthService.defaultAccount);
    dependencies = await testDependencies(accounts: accounts);
    await dependencies.settings.completeOnboarding();
    await tester.pumpWidget(SakinaApp(dependencies: dependencies));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tapText(tester, 'reader@test.dev');
    expect(find.text('Not backed up yet'), findsOneWidget);
    await tapText(tester, 'Backup');
    expect(find.textContaining('Backed up today'), findsOneWidget);
    await tapText(tester, 'Delete account');
    await tapText(tester, 'Delete');
    expect(accounts.deleted, isTrue);
    expect(dependencies.auth.isSignedIn, isFalse);
  });

  testWidgets('signing out without internet keeps the data on the phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    accounts = FakeAuthService(signedIn: FakeAuthService.defaultAccount);
    dependencies = await testDependencies(
      accounts: accounts,
      cloud: FakeCloudStore()..isOffline = true,
    );
    await dependencies.settings.completeOnboarding();
    await dependencies.bookmarks.toggle('a');
    await tester.pumpWidget(SakinaApp(dependencies: dependencies));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await reveal(tester, find.text('Sign out'));
    await tapText(tester, 'Yes, sign out');

    expect(dependencies.auth.isSignedIn, isFalse);
    expect(dependencies.bookmarks.ids, ['a']);
    expect(find.textContaining('not backed up yet'), findsOneWidget);
  });

  testWidgets('abandoning a password change keeps the user signed in', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    accounts = FakeAuthService(signedIn: FakeAuthService.defaultAccount);
    dependencies = await testDependencies(accounts: accounts);
    await dependencies.settings.completeOnboarding();
    await tester.pumpWidget(SakinaApp(dependencies: dependencies));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tapText(tester, 'reader@test.dev');
    await tapText(tester, 'Change password');
    await tapText(tester, 'Send code');
    await type(tester, 'Code', FakeAuthService.code);
    await tapText(tester, 'Verify');
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(dependencies.auth.isSignedIn, isTrue);
  });
}
