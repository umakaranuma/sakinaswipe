import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/features/subscription/data/revenue_cat_subscription_service.dart';
import 'package:sakina_swipe/features/subscription/domain/billing_setup.dart';
import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/revenue_cat_channel.dart';
import '../../support/test_dependencies.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final channel = RevenueCatChannel();
  late SharedPreferences preferences;

  RevenueCatSubscriptionService open() => RevenueCatSubscriptionService(
    setup: const BillingSetup(BillingMode.testStore, apiKey: 'test_key'),
    entitlement: 'pro',
    preferences: preferences,
  );

  setUp(() async {
    channel.install();
    preferences = await emptyPreferences();
  });
  tearDown(channel.remove);

  test("lists the offering with the store's prices, annual first", () async {
    final plans = await open().loadPlans();

    expect(plans.map((plan) => plan.priceLabel), [
      r'US$29.99 / year',
      r'US$4.99 / month',
    ]);
    expect(plans.first.highlight, '7-Day Free Trial');
    expect(plans.first.terms, contains('Free for 7 days'));
    expect(plans.last.highlight, isNull);
    expect(channel.setup?['apiKey'], 'test_key');
  });

  test('a purchase unlocks Pro, and is remembered for next launch', () async {
    final billing = open();
    final plan = (await billing.loadPlans()).first;
    channel.isEntitled = true;

    expect(await billing.purchase(plan), PurchaseOutcome.success);
    expect(billing.status.value.isPro, isTrue);
    expect(billing.status.value.managementUrl, 'https://store.test/manage');
    await pumpEventQueue();
    expect(open().status.value.isPro, isTrue);
  });

  test('a purchase without the entitlement is only pending', () async {
    final billing = open();
    final plan = (await billing.loadPlans()).first;

    expect(await billing.purchase(plan), PurchaseOutcome.pending);
    expect(billing.status.value.isPro, isFalse);
  });

  test('store errors become outcomes', () async {
    final billing = open();
    final plan = (await billing.loadPlans()).first;

    // RevenueCat's codes: 1 cancelled, 20 pending, 10 network.
    for (final (code, outcome) in [
      ('1', PurchaseOutcome.cancelled),
      ('20', PurchaseOutcome.pending),
      ('10', PurchaseOutcome.failed),
    ]) {
      channel.purchaseError = PlatformException(code: code);
      expect(await billing.purchase(plan), outcome);
    }
  });

  test('restore reports whether anything was found', () async {
    final billing = open();

    expect(await billing.restore(), PurchaseOutcome.nothingToRestore);
    channel.isEntitled = true;
    expect(await billing.restore(), PurchaseOutcome.success);
  });

  test('access granted elsewhere shows at launch and on restore', () async {
    channel
      ..isEntitled = true
      ..hasStaleCopy = true;
    final launched = open();
    await launched.start();
    expect(launched.status.value.isPro, isTrue);

    channel.hasStaleCopy = true;
    expect(await open().restore(), PurchaseOutcome.success);
  });

  test('a store that cannot be reached leaves the app free', () async {
    channel.remove();
    final billing = open();

    await billing.start();
    expect(billing.status.value.isPro, isFalse);
  });

  test('purchases belong to the signed-in account', () async {
    final billing = open();

    await billing.identify('user-1');
    expect(channel.setup?['appUserId'], 'user-1');
    expect(channel.userId, 'user-1');

    channel.isEntitled = true;
    await billing.start();
    expect(billing.status.value.isPro, isTrue);
  });

  test('signing out takes the membership away at once', () async {
    final billing = open();
    channel.isEntitled = true;
    await billing.identify('user-1');
    await billing.start();
    expect(billing.status.value.isPro, isTrue);

    await billing.identify(null);

    expect(billing.status.value.isPro, isFalse);
    expect(channel.userId, RevenueCatChannel.anonymousId);
    await pumpEventQueue();
    expect(open().status.value.isPro, isFalse);
  });
}
