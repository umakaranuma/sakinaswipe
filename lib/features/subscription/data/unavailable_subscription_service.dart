import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/subscription/data/designed_plans.dart';
import 'package:sakina_swipe/features/subscription/data/subscription_service.dart';
import 'package:sakina_swipe/features/subscription/domain/billing_setup.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_status.dart';
import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';

/// For release builds without a store key: lists the designed plans and never
/// charges or unlocks anything.
class UnavailableSubscriptionService implements SubscriptionService {
  @override
  BillingMode get mode => BillingMode.unavailable;

  @override
  final ValueListenable<ProStatus> status = ValueNotifier(ProStatus.free);

  @override
  Future<void> start() async {}

  @override
  Future<void> identify(String? userId) async {}

  @override
  Future<List<SubscriptionPlan>> loadPlans() async => designedPlans;

  @override
  Future<PurchaseOutcome> purchase(SubscriptionPlan plan) async =>
      PurchaseOutcome.unavailable;

  @override
  Future<PurchaseOutcome> restore() async => PurchaseOutcome.unavailable;
}
