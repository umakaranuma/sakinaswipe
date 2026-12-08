import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/subscription/data/designed_plans.dart';
import 'package:sakina_swipe/features/subscription/data/subscription_service.dart';
import 'package:sakina_swipe/features/subscription/domain/billing_setup.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_status.dart';
import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the tester chose in the pretend checkout.
enum TestCheckoutResult { paid, declined, cancelled }

/// Shows the pretend checkout for [plan].
typedef TestCheckout =
    Future<TestCheckoutResult> Function(SubscriptionPlan plan);

/// A stand-in store for development: every purchase is pretend, remembered on
/// this device, and can be ended again. Release builds never create it.
class LocalTestSubscriptionService
    implements SubscriptionService, SimulatedBilling {
  LocalTestSubscriptionService({
    required this._preferences,
    required this._checkout,
  }) : _status = ValueNotifier(_statusOf(_preferences.getString(_key)));

  static const _key = 'test_subscription';

  final SharedPreferences _preferences;
  final TestCheckout _checkout;
  final ValueNotifier<ProStatus> _status;

  static ProStatus _statusOf(String? planId) =>
      planId == null ? ProStatus.free : const ProStatus(isPro: true);

  @override
  BillingMode get mode => BillingMode.localTest;

  @override
  ValueListenable<ProStatus> get status => _status;

  @override
  Future<void> start() async {}

  @override
  Future<void> identify(String? userId) async {}

  @override
  Future<List<SubscriptionPlan>> loadPlans() async => designedPlans;

  @override
  Future<PurchaseOutcome> purchase(SubscriptionPlan plan) async {
    switch (await _checkout(plan)) {
      case TestCheckoutResult.paid:
        await _preferences.setString(_key, plan.id);
        _status.value = _statusOf(plan.id);
        return PurchaseOutcome.success;
      case TestCheckoutResult.declined:
        return PurchaseOutcome.failed;
      case TestCheckoutResult.cancelled:
        return PurchaseOutcome.cancelled;
    }
  }

  @override
  Future<PurchaseOutcome> restore() async => _status.value.isPro
      ? PurchaseOutcome.success
      : PurchaseOutcome.nothingToRestore;

  @override
  Future<void> endSubscription() async {
    await _preferences.remove(_key);
    _status.value = ProStatus.free;
  }
}
