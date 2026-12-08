import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/auth/data/auth_service.dart';
import 'package:sakina_swipe/features/auth/domain/account.dart';
import 'package:sakina_swipe/features/auth/domain/auth_problem.dart';

/// For builds without a Supabase project: nobody can sign in.
class UnavailableAuthService implements AuthService {
  @override
  bool get isAvailable => false;

  @override
  final ValueListenable<Account?> account = ValueNotifier(null);

  Never _refuse() => throw const AuthFailure(AuthProblem.unavailable);

  @override
  Future<void> sendCode(String email, CodePurpose purpose) async => _refuse();

  @override
  Future<void> verifyCode(
    String email,
    String code,
    CodePurpose purpose,
  ) async => _refuse();

  @override
  Future<void> setPassword(String password) async => _refuse();

  @override
  Future<void> signIn(String email, String password) async => _refuse();

  @override
  Future<void> signOut() async {}

  @override
  Future<void> deleteAccount() async => _refuse();
}
