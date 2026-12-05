import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';

/// The plans as designed, shown while no store supplies real ones.
const designedPlans = [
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
