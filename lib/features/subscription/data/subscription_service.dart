import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/subscription/domain/billing_setup.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_status.dart';
import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';

/// The billing boundary.
abstract interface class SubscriptionService {
  BillingMode get mode;

  /// What the user has paid for, as far as the app knows.
  ValueListenable<ProStatus> get status;

  /// Connects to billing and brings [status] up to date. Never throws.
  Future<void> start();

  /// Ties purchases to the signed-in user [userId], or to nobody when `null`.
  /// What the user has paid for then follows the account to other devices.
  /// Never throws.
  Future<void> identify(String? userId);

  /// The plans on offer, recommended first. Throws if they cannot be loaded.
  Future<List<SubscriptionPlan>> loadPlans();

  Future<PurchaseOutcome> purchase(SubscriptionPlan plan);

  Future<PurchaseOutcome> restore();
}

/// Billing whose purchases are pretend, so the app can also undo them.
abstract interface class SimulatedBilling {
  Future<void> endSubscription();
}
