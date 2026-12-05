import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/subscription/data/subscription_service.dart';
import 'package:sakina_swipe/features/subscription/domain/billing_setup.dart';
import 'package:sakina_swipe/features/subscription/domain/feature_access.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_feature.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_status.dart';
import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';

/// The user's Pro membership, and the one place that decides what it unlocks.
class ProController extends ChangeNotifier implements FeatureAccess {
  ProController(this._service) {
    _service.status.addListener(notifyListeners);
  }

  final SubscriptionService _service;

  ProStatus get status => _service.status.value;
  bool get isPro => status.isPro;
  BillingMode get billing => _service.mode;
  bool get canEndTestSubscription => isPro && _service is SimulatedBilling;

  @override
  bool allows(ProFeature feature) => isPro;

  Future<void> start() => _service.start();

  Future<List<SubscriptionPlan>> loadPlans() => _service.loadPlans();

  Future<PurchaseOutcome> purchase(SubscriptionPlan plan) =>
      _service.purchase(plan);

  Future<PurchaseOutcome> restore() => _service.restore();

  Future<void> endTestSubscription() async {
    if (_service case final SimulatedBilling billing) {
      await billing.endSubscription();
    }
  }

  @override
  void dispose() {
    _service.status.removeListener(notifyListeners);
    super.dispose();
  }
}
