/// What the app asks of an email address, a password and an emailed code
/// before it bothers the server. The server stays the final judge.
abstract final class CredentialRules {
  static const minPasswordLength = 8;

  /// Digits in the code Supabase emails. Its dashboard setting must match.
  static const codeLength = 6;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  /// Trimmed and lower-cased, as the server stores it.
  static String normaliseEmail(String raw) => raw.trim().toLowerCase();

  static bool isEmail(String raw) => _email.hasMatch(normaliseEmail(raw));

  /// What is wrong with [password], or `null` when it will do.
  static String? passwordProblem(String password) {
    if (password.length < minPasswordLength) {
      return 'Use at least $minPasswordLength characters.';
    }
    if (!password.contains(RegExp('[A-Za-z]')) ||
        !password.contains(RegExp('[0-9]'))) {
      return 'Use letters and numbers.';
    }
    return null;
  }

  static bool isCode(String raw) =>
      RegExp('^[0-9]{$codeLength}\$').hasMatch(raw.trim());
}
