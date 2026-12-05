import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_status.dart';
import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';

/// What [info] says about the [entitlement] that unlocks Pro.
ProStatus proStatusFrom(CustomerInfo info, String entitlement) {
  final active = info.entitlements.active[entitlement];
  if (active == null) return ProStatus.free;

  return ProStatus(
    isPro: true,
    expiresAt: DateTime.tryParse(active.expirationDate ?? ''),
    willRenew: active.willRenew,
    managementUrl: info.managementURL,
  );
}

/// A store package as the paywall shows it, with the store's own price.
SubscriptionPlan planFrom(Package package) {
  final product = package.storeProduct;
  final type = package.packageType;
  final period = switch (type) {
    PackageType.annual => 'year',
    PackageType.sixMonth => '6 months',
    PackageType.threeMonth => '3 months',
    PackageType.twoMonth => '2 months',
    PackageType.monthly => 'month',
    PackageType.weekly => 'week',
    PackageType.lifetime || PackageType.custom || PackageType.unknown => null,
  };
  final price = period == null
      ? product.priceString
      : '${product.priceString} / $period';
  // Google only offers a free phase to people who are eligible for it.
  final trial = product.defaultOption?.freePhase?.billingPeriod;
  final trialLength = trial == null ? null : (trial.value, trial.unit.name);

  final description = switch (type) {
    PackageType.lifetime => 'One payment, yours to keep',
    PackageType.annual when product.pricePerMonthString != null =>
      '${product.pricePerMonthString}/mo equivalent',
    PackageType.annual => 'Billed yearly',
    PackageType.monthly => 'Flexible monthly access',
    _ => product.title,
  };
  final callToAction = switch (type) {
    PackageType.lifetime => 'Unlock Pro',
    PackageType.annual => 'Subscribe Yearly',
    PackageType.monthly => 'Subscribe Monthly',
    _ => 'Subscribe',
  };

  if (trialLength case (final count, final unit)) {
    final label = '$count-${unit[0].toUpperCase()}${unit.substring(1)}';
    final length = '$count $unit${count == 1 ? '' : 's'}';
    return SubscriptionPlan(
      id: package.identifier,
      priceLabel: price,
      description: description,
      highlight: '$label Free Trial',
      callToAction: 'Start $label Free Trial',
      terms:
          'Free for $length, then $price until you cancel in store settings.',
    );
  }

  return SubscriptionPlan(
    id: package.identifier,
    priceLabel: price,
    description: description,
    highlight: type == PackageType.annual ? 'Best Value' : null,
    callToAction: callToAction,
    terms: switch (type) {
      PackageType.lifetime => 'Paid once. It does not renew.',
      _ => 'Renews automatically. Cancel anytime in store settings.',
    },
  );
}

/// What a failed purchase or restore means for the user.
PurchaseOutcome outcomeOf(PlatformException error) {
  if (int.tryParse(error.code) == null) return PurchaseOutcome.failed;

  return switch (PurchasesErrorHelper.getErrorCode(error)) {
    PurchasesErrorCode.purchaseCancelledError => PurchaseOutcome.cancelled,
    PurchasesErrorCode.paymentPendingError => PurchaseOutcome.pending,
    PurchasesErrorCode.purchaseNotAllowedError => PurchaseOutcome.unavailable,
    _ => PurchaseOutcome.failed,
  };
}
