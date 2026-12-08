import 'package:flutter/foundation.dart';

/// A signed-in user.
@immutable
class Account {
  const Account({required this.id, required this.email});

  /// Stable across devices; it is also the user's id in billing.
  final String id;
  final String email;

  @override
  bool operator ==(Object other) =>
      other is Account && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);
}
