import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/auth/domain/account.dart';
import 'package:sakina_swipe/features/subscription/data/subscription_service.dart';
import 'package:sakina_swipe/features/subscription/domain/billing_setup.dart';
import 'package:sakina_swipe/features/subscription/domain/feature_access.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_feature.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_status.dart';
import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';

/// The user's Pro membership, and the one place that decides what it unlocks.
///
/// Only signed-in users can buy or restore, and what they own follows their
/// account.
class ProController extends ChangeNotifier implements FeatureAccess {
  ProController(this._service, {required this._accounts}) {
    _service.status.addListener(notifyListeners);
    _accounts.addListener(_followAccount);
  }

  final SubscriptionService _service;
  final ValueListenable<Account?> _accounts;

  ProStatus get status => _service.status.value;
  bool get isPro => status.isPro;
  BillingMode get billing => _service.mode;
  bool get canEndTestSubscription => isPro && _service is SimulatedBilling;

  @override
  bool allows(ProFeature feature) => isPro;

  Future<void> start() async {
    await _service.identify(_accounts.value?.id);
    await _service.start();
  }

  void _followAccount() => unawaited(_service.identify(_accounts.value?.id));

  Future<List<SubscriptionPlan>> loadPlans() => _service.loadPlans();

  Future<PurchaseOutcome> purchase(SubscriptionPlan plan) async =>
      _accounts.value == null
      ? PurchaseOutcome.signInRequired
      : _service.purchase(plan);

  Future<PurchaseOutcome> restore() async => _accounts.value == null
      ? PurchaseOutcome.signInRequired
      : _service.restore();

  Future<void> endTestSubscription() async {
    if (_service case final SimulatedBilling billing) {
      await billing.endSubscription();
    }
  }

  @override
  void dispose() {
    _service.status.removeListener(notifyListeners);
    _accounts.removeListener(_followAccount);
    super.dispose();
  }
}
