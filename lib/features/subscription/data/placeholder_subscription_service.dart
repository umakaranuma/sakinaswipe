import 'package:sakina_swipe/features/subscription/data/subscription_service.dart';
import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';

/// Stand-in until store billing is configured: lists the designed plans and
/// never charges anyone.
class PlaceholderSubscriptionService implements SubscriptionService {
  const PlaceholderSubscriptionService();

  static const _plans = [
    SubscriptionPlan(
      id: 'pro_annual',
      priceLabel: r'$29.99 / year',
      description: r'$2.50/mo equivalent',
      highlight: '7-Day Free Trial · Best Value',
      callToAction: 'Start 7-Day Free Trial',
      terms:
          'Free for 7 days, then billed annually unless canceled anytime in '
          'store settings.',
    ),
    SubscriptionPlan(
      id: 'pro_monthly',
      priceLabel: r'$4.99 / month',
      description: 'Flexible monthly access',
      callToAction: 'Subscribe Monthly',
      terms: 'Billed monthly. Cancel anytime in store settings.',
    ),
  ];

  @override
  Future<List<SubscriptionPlan>> loadPlans() async => _plans;

  @override
  Future<PurchaseOutcome> purchase(SubscriptionPlan plan) async =>
      PurchaseOutcome.unavailable;

  @override
  Future<PurchaseOutcome> restore() async => PurchaseOutcome.unavailable;
}
