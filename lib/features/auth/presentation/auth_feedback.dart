import 'package:sakina_swipe/features/auth/domain/auth_problem.dart';

/// User-facing wording for a failed account step.
extension AuthFeedback on AuthProblem {
  String get message => switch (this) {
    AuthProblem.unavailable => 'Accounts are not available yet.',
    AuthProblem.invalidCredentials => 'The email or password is not right.',
    AuthProblem.invalidCode => 'That code is wrong or has expired.',
    AuthProblem.weakPassword => 'Choose a stronger password.',
    AuthProblem.tooManyRequests =>
      'Too many attempts. Please wait a minute and try again.',
    AuthProblem.network => 'No connection. Check the internet and try again.',
    AuthProblem.unknown => 'Something went wrong. Please try again.',
  };
}
