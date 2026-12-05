import 'package:flutter/foundation.dart';

/// What the user has paid for.
@immutable
class ProStatus {
  const ProStatus({
    required this.isPro,
    this.expiresAt,
    this.willRenew = false,
    this.managementUrl,
  });

  factory ProStatus.fromJson(Map<String, Object?> json) => ProStatus(
    isPro: json['isPro'] as bool? ?? false,
    expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? ''),
    willRenew: json['willRenew'] as bool? ?? false,
    managementUrl: json['managementUrl'] as String?,
  );

  static const free = ProStatus(isPro: false);

  final bool isPro;

  /// When the current period ends; null if it does not end.
  final DateTime? expiresAt;
  final bool willRenew;

  /// The store page where the subscription is changed or cancelled.
  final String? managementUrl;

  /// When access stops for certain: only a subscription that will not renew
  /// has such a date.
  DateTime? get endsAt => willRenew ? null : expiresAt;

  Map<String, Object?> toJson() => {
    'isPro': isPro,
    'expiresAt': expiresAt?.toIso8601String(),
    'willRenew': willRenew,
    'managementUrl': managementUrl,
  };

  @override
  bool operator ==(Object other) =>
      other is ProStatus &&
      other.isPro == isPro &&
      other.expiresAt == expiresAt &&
      other.willRenew == willRenew &&
      other.managementUrl == managementUrl;

  @override
  int get hashCode => Object.hash(isPro, expiresAt, willRenew, managementUrl);
}
