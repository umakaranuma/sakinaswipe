import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Plays RevenueCat's native side, answering the plugin's channel with the
/// shapes its models read.
class RevenueCatChannel {
  static const _channel = MethodChannel('purchases_flutter');
  static const _date = '2026-01-15T08:00:00Z';

  static const anonymousId = r'$RCAnonymousID:test';

  var isEntitled = false;

  /// Whether the SDK still holds a copy from before Pro was granted.
  var hasStaleCopy = false;

  /// Whom purchases belong to now.
  var userId = anonymousId;
  PlatformException? purchaseError;

  /// What the SDK was configured with.
  Map<Object?, Object?>? setup;

  void install() {
    isEntitled = false;
    hasStaleCopy = false;
    purchaseError = null;
    _messenger.setMockMethodCallHandler(_channel, _answer);
  }

  void remove() => _messenger.setMockMethodCallHandler(_channel, null);

  TestDefaultBinaryMessenger get _messenger =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  Future<Object?> _answer(MethodCall call) async {
    switch (call.method) {
      case 'setupPurchases':
        setup = call.arguments as Map<Object?, Object?>;
        return null;
      case 'getCustomerInfo' || 'restorePurchases':
        return _customerInfo;
      case 'invalidateCustomerInfoCache':
        hasStaleCopy = false;
        return null;
      case 'getAppUserID':
        return userId;
      case 'isAnonymous':
        return userId.startsWith(r'$RCAnonymousID');
      case 'logIn':
        userId =
            (call.arguments as Map<Object?, Object?>)['appUserID']! as String;
        return {'customerInfo': _customerInfo, 'created': false};
      case 'logOut':
        userId = anonymousId;
        return _customerInfo;
      case 'getOfferings':
        return _offerings;
      case 'purchasePackage':
        if (purchaseError case final error?) throw error;
        return {
          'customerInfo': _customerInfo,
          'transaction': {
            'transactionIdentifier': 't1',
            'productIdentifier': 'pro_annual',
            'purchaseDate': _date,
          },
        };
      default:
        return null;
    }
  }

  Map<String, Object?> get _customerInfo {
    final entitlements = {
      if (isEntitled && !hasStaleCopy)
        'pro': {
          'identifier': 'pro',
          'isActive': true,
          'willRenew': true,
          'latestPurchaseDate': _date,
          'originalPurchaseDate': _date,
          'productIdentifier': 'pro_annual',
          'isSandbox': true,
          'expirationDate': '2027-01-15T08:00:00Z',
        },
    };
    return {
      'entitlements': {'all': entitlements, 'active': entitlements},
      'allPurchaseDates': <String, Object?>{},
      'activeSubscriptions': <String>[],
      'allPurchasedProductIdentifiers': <String>[],
      'nonSubscriptionTransactions': <Object?>[],
      'firstSeen': _date,
      'originalAppUserId': 'anonymous',
      'allExpirationDates': <String, Object?>{},
      'requestDate': _date,
      'managementURL': 'https://store.test/manage',
    };
  }

  Map<String, Object?> get _offerings {
    final offering = {
      'identifier': 'default',
      'serverDescription': 'Sakina Pro',
      'metadata': <String, Object>{},
      // Deliberately out of order.
      'availablePackages': [
        _package('MONTHLY', r'US$4.99'),
        _package('ANNUAL', r'US$29.99', trialDays: 7),
      ],
    };
    return {
      'all': {'default': offering},
      'current': offering,
    };
  }

  Map<String, Object?> _package(String type, String price, {int? trialDays}) {
    final id = 'pro_${type.toLowerCase()}';
    return {
      'identifier': id,
      'packageType': type,
      'presentedOfferingContext': {'offeringIdentifier': 'default'},
      'product': {
        'identifier': id,
        'description': 'Sakina Pro',
        'title': 'Sakina Pro',
        'price': 1.0,
        'priceString': price,
        'currencyCode': 'USD',
        if (trialDays != null)
          'defaultOption': {
            'id': 'base',
            'storeProductId': id,
            'productId': id,
            'pricingPhases': <Object?>[],
            'tags': <String>[],
            'isBasePlan': true,
            'isPrepaid': false,
            'freePhase': {
              'billingPeriod': {
                'unit': 'DAY',
                'value': trialDays,
                'iso8601': 'P${trialDays}D',
              },
              'price': {
                'formatted': 'Free',
                'amountMicros': 0,
                'currencyCode': 'USD',
              },
            },
          },
      },
    };
  }
}
