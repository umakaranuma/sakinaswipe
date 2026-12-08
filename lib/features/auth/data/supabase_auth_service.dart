import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/auth/data/auth_service.dart';
import 'package:sakina_swipe/features/auth/domain/account.dart';
import 'package:sakina_swipe/features/auth/domain/auth_problem.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

/// Accounts on Supabase Auth: email codes, then a password.
///
/// Signing up emails a code with `signInWithOtp`; entering it signs the user
/// in, and the password is set on that session. Resetting a password does the
/// same with a recovery code.
class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._client)
    : _account = ValueNotifier(_accountOf(_client.auth.currentUser)) {
    // The service lives as long as the app, so the subscription is never ended.
    _client.auth.onAuthStateChange.listen(
      (state) => _account.value = _accountOf(state.session?.user),
    );
  }

  final supabase.SupabaseClient _client;
  final ValueNotifier<Account?> _account;

  /// The SQL function that deletes the caller; see docs/ACCOUNTS.md.
  static const deleteFunction = 'delete_my_account';

  @override
  bool get isAvailable => true;

  @override
  ValueListenable<Account?> get account => _account;

  static Account? _accountOf(supabase.User? user) {
    final email = user?.email;
    return user == null || email == null
        ? null
        : Account(id: user.id, email: email);
  }

  @override
  Future<void> sendCode(String email, CodePurpose purpose) => _guard(() async {
    switch (purpose) {
      case CodePurpose.signUp:
        await _client.auth.signInWithOtp(email: email, shouldCreateUser: true);
      case CodePurpose.resetPassword:
        await _client.auth.resetPasswordForEmail(email);
    }
  });

  @override
  Future<void> verifyCode(String email, String code, CodePurpose purpose) =>
      _guard(
        () async {
          await _client.auth.verifyOTP(
            email: email,
            token: code,
            type: switch (purpose) {
              CodePurpose.signUp => supabase.OtpType.email,
              CodePurpose.resetPassword => supabase.OtpType.recovery,
            },
          );
        },
        // A wrong code is the usual reason for a rejected request here.
        rejected: AuthProblem.invalidCode,
      );

  @override
  Future<void> setPassword(String password) => _guard(() async {
    await _client.auth.updateUser(supabase.UserAttributes(password: password));
  });

  @override
  Future<void> signIn(String email, String password) => _guard(() async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }, rejected: AuthProblem.invalidCredentials);

  @override
  Future<void> signOut() => _guard(() => _client.auth.signOut());

  @override
  Future<void> deleteAccount() => _guard(() async {
    await _client.rpc<void>(deleteFunction);
    // The user no longer exists, so only this device can be signed out.
    await _client.auth.signOut(scope: supabase.SignOutScope.local);
  });

  /// Runs [step], turning what Supabase throws into an [AuthFailure].
  Future<void> _guard(
    Future<void> Function() step, {
    AuthProblem rejected = AuthProblem.unknown,
  }) async {
    try {
      await step();
    } on AuthFailure {
      rethrow;
    } on supabase.AuthWeakPasswordException {
      throw const AuthFailure(AuthProblem.weakPassword);
    } on supabase.AuthRetryableFetchException {
      throw const AuthFailure(AuthProblem.network);
    } on supabase.AuthException catch (error) {
      debugPrint('Auth step refused: ${error.statusCode} ${error.code}');
      throw AuthFailure(_problemOf(error, rejected));
    } on SocketException {
      throw const AuthFailure(AuthProblem.network);
    } on supabase.PostgrestException catch (error) {
      debugPrint('Account call failed: ${error.message}');
      throw const AuthFailure(AuthProblem.unknown);
    }
  }

  static AuthProblem _problemOf(
    supabase.AuthException error,
    AuthProblem rejected,
  ) {
    return switch (error.code) {
      'invalid_credentials' => AuthProblem.invalidCredentials,
      'otp_expired' => AuthProblem.invalidCode,
      'weak_password' => AuthProblem.weakPassword,
      'over_email_send_rate_limit' ||
      'over_request_rate_limit' => AuthProblem.tooManyRequests,
      _ => error.statusCode == '429' ? AuthProblem.tooManyRequests : rejected,
    };
  }
}
