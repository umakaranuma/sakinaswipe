import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/auth/domain/account.dart';

/// Why a code was emailed, and so what it unlocks.
enum CodePurpose { signUp, resetPassword }

/// The accounts boundary. Every step throws an `AuthFailure` when it fails.
abstract interface class AuthService {
  /// Whether this build can create accounts at all.
  bool get isAvailable;

  /// The signed-in user, or `null`.
  ValueListenable<Account?> get account;

  /// Emails a one-time code that proves ownership of [email].
  Future<void> sendCode(String email, CodePurpose purpose);

  /// Checks the emailed [code]. On success the user is signed in, but has
  /// to choose a password with [setPassword] before the account is complete.
  Future<void> verifyCode(String email, String code, CodePurpose purpose);

  /// Sets the password of the user that [verifyCode] has just signed in.
  Future<void> setPassword(String password);

  Future<void> signIn(String email, String password);

  Future<void> signOut();

  /// Removes the account and everything stored for it.
  Future<void> deleteAccount();
}
