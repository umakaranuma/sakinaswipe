import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:sakina_swipe/core/utils/memoized.dart';
import 'package:sakina_swipe/features/subscription/data/revenue_cat_mapping.dart';
import 'package:sakina_swipe/features/subscription/data/subscription_service.dart';
import 'package:sakina_swipe/features/subscription/domain/billing_setup.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_status.dart';
import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Purchases through RevenueCat, with the store or its Test Store behind it.
class RevenueCatSubscriptionService implements SubscriptionService {
  RevenueCatSubscriptionService({
    required this._setup,
    required this._entitlement,
    required this._preferences,
  }) : _status = ValueNotifier(_lastKnown(_preferences));

  static const _cacheKey = 'pro_status';

  final BillingSetup _setup;
  final String _entitlement;
  final SharedPreferences _preferences;
  final ValueNotifier<ProStatus> _status;
  final _packages = <String, Package>{};
  String? _userId;
  late final _configured = Memoized(_configure);

  /// Shown until RevenueCat answers, so Pro users never start out locked.
  static ProStatus _lastKnown(SharedPreferences preferences) {
    final source = preferences.getString(_cacheKey);
    return source == null
        ? ProStatus.free
        : ProStatus.fromJson(jsonDecode(source) as Map<String, Object?>);
  }

  @override
  BillingMode get mode => _setup.mode;

  @override
  ValueListenable<ProStatus> get status => _status;

  @override
  Future<void> start() async {
    try {
      await _configured();
      await _skipCache();
      _apply(await Purchases.getCustomerInfo());
    } on Exception catch (error) {
      debugPrint('Could not reach billing: $error');
    }
  }

  @override
  Future<void> identify(String? userId) async {
    _userId = userId;
    // Whoever signs out takes their membership with them, even when offline.
    if (userId == null) _publish(ProStatus.free);
    try {
      await _configured();
      if (userId == null) {
        if (!await Purchases.isAnonymous) await Purchases.logOut();
      } else if (await Purchases.appUserID != userId) {
        _apply((await Purchases.logIn(userId)).customerInfo);
      }
    } on Exception catch (error) {
      debugPrint('Could not switch billing user: $error');
    }
  }

  @override
  Future<List<SubscriptionPlan>> loadPlans() async {
    await _configured();
    final offering = (await Purchases.getOfferings()).current;
    final packages = [...?offering?.availablePackages]
      ..sort((a, b) => _rank(a).compareTo(_rank(b)));
    _packages
      ..clear()
      ..addEntries([for (final p in packages) MapEntry(p.identifier, p)]);
    return [for (final package in packages) planFrom(package)];
  }

  @override
  Future<PurchaseOutcome> purchase(SubscriptionPlan plan) async {
    final package = _packages[plan.id];
    if (package == null) return PurchaseOutcome.failed;

    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _apply(result.customerInfo);
      return _status.value.isPro
          ? PurchaseOutcome.success
          : PurchaseOutcome.pending;
    } on PlatformException catch (error) {
      debugPrint('Purchase of ${plan.id} failed: $error');
      return outcomeOf(error);
    }
  }

  @override
  Future<PurchaseOutcome> restore() async {
    try {
      await _configured();
      await _skipCache();
      _apply(await Purchases.restorePurchases());
      return _status.value.isPro
          ? PurchaseOutcome.success
          : PurchaseOutcome.nothingToRestore;
    } on PlatformException catch (error) {
      debugPrint('Restore failed: $error');
      return outcomeOf(error);
    }
  }

  Future<void> _configure() async {
    final configuration = PurchasesConfiguration(_setup.apiKey)
      ..appUserID = _userId
      // The app has no ads, so no advertising identifier is collected.
      ..automaticDeviceIdentifierCollectionEnabled = false;
    await Purchases.configure(configuration);
    // Renewals, expiries and purchases made elsewhere.
    Purchases.addCustomerInfoUpdateListener(_apply);
  }

  /// Makes the next read ask RevenueCat rather than its saved copy, which
  /// would hide access granted or refunded in the last few minutes. Offline,
  /// the last known status stays.
  Future<void> _skipCache() => Purchases.invalidateCustomerInfoCache();

  void _apply(CustomerInfo info) => _publish(proStatusFrom(info, _entitlement));

  void _publish(ProStatus next) {
    _status.value = next;
    unawaited(_preferences.setString(_cacheKey, jsonEncode(next.toJson())));
  }

  static int _rank(Package package) => switch (package.packageType) {
    PackageType.annual => 0,
    PackageType.monthly => 1,
    _ => 2,
  };
}
