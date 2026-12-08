import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/auth/data/auth_service.dart';
import 'package:sakina_swipe/features/auth/domain/account.dart';
import 'package:sakina_swipe/features/auth/domain/auth_problem.dart';

/// Who is signed in. Every step answers with the [AuthProblem] that stopped
/// it, or `null` when it worked.
class AuthController extends ChangeNotifier {
  AuthController(this._service) {
    _service.account.addListener(notifyListeners);
  }

  final AuthService _service;

  Account? get account => _service.account.value;
  bool get isSignedIn => account != null;
  bool get isAvailable => _service.isAvailable;

  Future<AuthProblem?> sendCode(String email, CodePurpose purpose) =>
      _attempt(() => _service.sendCode(email, purpose));

  Future<AuthProblem?> verifyCode(
    String email,
    String code,
    CodePurpose purpose,
  ) => _attempt(() => _service.verifyCode(email, code, purpose));

  Future<AuthProblem?> setPassword(String password) =>
      _attempt(() => _service.setPassword(password));

  Future<AuthProblem?> signIn(String email, String password) =>
      _attempt(() => _service.signIn(email, password));

  Future<AuthProblem?> signOut() => _attempt(_service.signOut);

  Future<AuthProblem?> deleteAccount() => _attempt(_service.deleteAccount);

  Future<AuthProblem?> _attempt(Future<void> Function() step) async {
    try {
      await step();
      return null;
    } on AuthFailure catch (failure) {
      return failure.problem;
    }
  }

  @override
  void dispose() {
    _service.account.removeListener(notifyListeners);
    super.dispose();
  }
}
