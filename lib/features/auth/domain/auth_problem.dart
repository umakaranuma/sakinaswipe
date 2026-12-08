/// Why an account step failed, in terms the screens can explain.
enum AuthProblem {
  /// Accounts are not set up in this build.
  unavailable,
  invalidCredentials,

  /// The emailed code is wrong, or has expired.
  invalidCode,
  weakPassword,
  tooManyRequests,
  network,
  unknown,
}

/// Thrown by an `AuthService` when a step fails.
class AuthFailure implements Exception {
  const AuthFailure(this.problem);

  final AuthProblem problem;

  @override
  String toString() => 'AuthFailure($problem)';
}
