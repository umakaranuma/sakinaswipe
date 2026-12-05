import 'package:flutter/foundation.dart';

/// How a build of the app takes payments.
enum BillingMode {
  /// RevenueCat with a store key: real purchases, or the store's sandbox.
  store,

  /// RevenueCat's Test Store: simulated purchases, debug builds only.
  testStore,

  /// The app's own pretend checkout, for development without any keys.
  localTest,

  /// Nothing can be bought.
  unavailable;

  /// Whether purchases are pretend.
  bool get isTest => this == testStore || this == localTest;
}

@immutable
class BillingSetup {
  const BillingSetup(this.mode, {this.apiKey = ''});

  /// Picks the mode from RevenueCat's public keys.
  ///
  /// Only debug builds ever simulate a purchase: a release without a store key
  /// sells nothing. Secret `sk_` keys are refused, as are Test Store keys
  /// outside debug builds, where RevenueCat's SDK would crash on purpose.
  factory BillingSetup.resolve({
    required bool isDebug,
    required String testKey,
    required String storeKey,
  }) {
    final key = isDebug && testKey.isNotEmpty ? testKey : storeKey;
    final isSecret = key.startsWith('sk_');
    final isTestKey = key.startsWith('test_');

    if (key.isNotEmpty && !isSecret) {
      if (!isTestKey) return BillingSetup(BillingMode.store, apiKey: key);
      if (isDebug) return BillingSetup(BillingMode.testStore, apiKey: key);
    }
    return BillingSetup(
      isDebug ? BillingMode.localTest : BillingMode.unavailable,
    );
  }

  final BillingMode mode;

  /// The key RevenueCat is configured with, if it is used.
  final String apiKey;
}
