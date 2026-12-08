import 'package:sakina_swipe/features/subscription/domain/pro_status.dart';

/// User-facing wording for where a membership stands.
extension PlanSummary on ProStatus {
  String get summary {
    if (!isPro) return 'Free plan';

    final date = expiresAt?.toLocal().toIso8601String().substring(0, 10);
    if (date == null) return 'Thank you for your support';
    return willRenew ? 'Renews on $date' : 'Ends on $date';
  }
}
