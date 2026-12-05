import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_feature.dart';

/// Answers whether a Pro feature may be used now, and says when that changes.
/// Every lock in the app asks here.
abstract interface class FeatureAccess implements Listenable {
  bool allows(ProFeature feature);
}
