import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';

/// User-facing wording for the result of a purchase or restore.
extension PurchaseFeedback on PurchaseOutcome {
  /// `null` when there is nothing worth saying (the user backed out).
  String? get message => switch (this) {
    PurchaseOutcome.success => 'Welcome to Sakina Pro.',
    PurchaseOutcome.cancelled => null,
    PurchaseOutcome.pending =>
      'Your payment is pending. Pro unlocks once it clears.',
    PurchaseOutcome.nothingToRestore => 'No previous purchase found.',
    PurchaseOutcome.unavailable => 'Purchases are not available yet.',
    PurchaseOutcome.signInRequired => 'Sign in to buy or restore Sakina Pro.',
    PurchaseOutcome.failed =>
      'The payment did not go through. Please try again.',
  };
}
