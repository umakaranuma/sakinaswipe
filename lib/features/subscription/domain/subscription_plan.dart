import 'package:flutter/foundation.dart';

/// A purchasable Sakina Pro offer.
@immutable
class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.priceLabel,
    required this.description,
    required this.callToAction,
    this.highlight,
    this.terms,
  });

  final String id;

  /// Localised price with period, e.g. "$4.99 / month".
  final String priceLabel;
  final String description;
  final String callToAction;

  /// Badge for the recommended plan.
  final String? highlight;

  /// Billing terms shown while this plan is selected.
  final String? terms;
}

enum PurchaseOutcome {
  success,
  cancelled,

  /// Paid for, but the store has not confirmed it yet.
  pending,
  nothingToRestore,

  /// Billing is not connected in this build.
  unavailable,

  /// Only signed-in users can buy or restore.
  signInRequired,
  failed,
}
