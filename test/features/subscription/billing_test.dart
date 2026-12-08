import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/core/config/app_config.dart';
import 'package:sakina_swipe/features/auth/domain/account.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';
import 'package:sakina_swipe/features/subscription/data/designed_plans.dart';
import 'package:sakina_swipe/features/subscription/data/local_test_subscription_service.dart';
import 'package:sakina_swipe/features/subscription/data/unavailable_subscription_service.dart';
import 'package:sakina_swipe/features/subscription/domain/billing_setup.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_status.dart';
import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fakes.dart';
import '../../support/test_dependencies.dart';

void main() {
  group('BillingSetup', () {
    BillingSetup resolve({
      bool isDebug = false,
      String test = '',
      String store = '',
    }) =>
        BillingSetup.resolve(isDebug: isDebug, testKey: test, storeKey: store);

    test('only debug builds ever simulate a purchase', () {
      expect(resolve(isDebug: true).mode, BillingMode.localTest);
      expect(
        resolve(isDebug: true, test: 'test_a').mode,
        BillingMode.testStore,
      );
      expect(resolve().mode, BillingMode.unavailable);
      expect(resolve(test: 'test_a').mode, BillingMode.unavailable);
      expect(resolve(store: 'test_a').mode, BillingMode.unavailable);
    });

    test('uses the store key, and the test key first while debugging', () {
      expect(resolve(store: 'goog_a').mode, BillingMode.store);
      expect(resolve(isDebug: true, store: 'goog_a').mode, BillingMode.store);
      expect(
        resolve(isDebug: true, test: 'test_a', store: 'goog_a').apiKey,
        'test_a',
      );
      expect(resolve(test: 'test_a', store: 'goog_a').apiKey, 'goog_a');
    });

    test('a build without any define takes payments through Google Play', () {
      expect(AppConfig.revenueCatAndroidKey, startsWith('goog_'));
      for (final isDebug in [true, false]) {
        final setup = BillingSetup.resolve(
          isDebug: isDebug,
          testKey: AppConfig.revenueCatTestKey,
          storeKey: AppConfig.revenueCatAndroidKey,
        );
        expect(setup.mode, BillingMode.store);
        expect(setup.apiKey, AppConfig.revenueCatAndroidKey);
      }
    });

    test('refuses a secret key', () {
      expect(resolve(store: 'sk_secret').mode, BillingMode.unavailable);
      final debug = resolve(isDebug: true, store: 'sk_secret');
      expect(debug.mode, BillingMode.localTest);
      expect(debug.apiKey, isEmpty);
    });
  });

  group('LocalTestSubscriptionService', () {
    late SharedPreferences preferences;
    var answer = TestCheckoutResult.paid;

    LocalTestSubscriptionService service() => LocalTestSubscriptionService(
      preferences: preferences,
      checkout: (_) async => answer,
    );

    setUp(() async => preferences = await emptyPreferences());

    test('unlocks only when the pretend payment succeeds', () async {
      final billing = service();
      Future<PurchaseOutcome> buy(TestCheckoutResult result) {
        answer = result;
        return billing.purchase(designedPlans.first);
      }

      expect(
        await buy(TestCheckoutResult.cancelled),
        PurchaseOutcome.cancelled,
      );
      expect(await buy(TestCheckoutResult.declined), PurchaseOutcome.failed);
      expect(billing.status.value, ProStatus.free);
      expect(await billing.restore(), PurchaseOutcome.nothingToRestore);

      expect(await buy(TestCheckoutResult.paid), PurchaseOutcome.success);
      expect(billing.status.value.isPro, isTrue);
    });

    test('remembers the purchase until it is ended', () async {
      answer = TestCheckoutResult.paid;
      await service().purchase(designedPlans.last);

      final reopened = service();
      expect(reopened.status.value.isPro, isTrue);
      await reopened.endSubscription();
      expect(service().status.value.isPro, isFalse);
    });
  });

  group('ProController', () {
    test('only a signed-in user can buy or restore', () async {
      final accounts = ValueNotifier<Account?>(null);
      final pro = ProController(
        LocalTestSubscriptionService(
          preferences: await emptyPreferences(),
          checkout: (_) async => TestCheckoutResult.paid,
        ),
        accounts: accounts,
      );

      expect(
        await pro.purchase(designedPlans.first),
        PurchaseOutcome.signInRequired,
      );
      expect(await pro.restore(), PurchaseOutcome.signInRequired);
      expect(pro.isPro, isFalse);

      accounts.value = FakeAuthService.defaultAccount;
      expect(await pro.purchase(designedPlans.first), PurchaseOutcome.success);
    });

    test('billing follows whoever is signed in', () async {
      final accounts = ValueNotifier<Account?>(FakeAuthService.defaultAccount);
      final billing = _RecordingBilling();
      final pro = ProController(billing, accounts: accounts);

      await pro.start();
      accounts.value = null;
      accounts.value = const Account(id: 'user-2', email: 'two@test.dev');

      expect(billing.users, ['user-1', null, 'user-2']);
    });
  });
}

/// Remembers whom billing was told about.
class _RecordingBilling extends UnavailableSubscriptionService {
  final users = <String?>[];

  @override
  Future<void> identify(String? userId) async => users.add(userId);
}
