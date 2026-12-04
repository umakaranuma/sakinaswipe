import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';

/// Billing boundary. The RevenueCat integration will implement this.
abstract interface class SubscriptionService {
  /// Available plans, recommended first.
  Future<List<SubscriptionPlan>> loadPlans();

  Future<PurchaseOutcome> purchase(SubscriptionPlan plan);

  Future<PurchaseOutcome> restore();
}
