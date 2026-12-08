import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/features/auth/application/auth_controller.dart';
import 'package:sakina_swipe/features/auth/data/auth_service.dart';
import 'package:sakina_swipe/features/auth/domain/credential_rules.dart';
import 'package:sakina_swipe/features/auth/presentation/auth_feedback.dart';
import 'package:sakina_swipe/features/auth/presentation/email_code_screen.dart';
import 'package:sakina_swipe/features/auth/presentation/widgets/auth_field.dart';
import 'package:sakina_swipe/features/auth/presentation/widgets/auth_scaffold.dart';

/// Signs in with an email and password, and leads to creating an account or
/// resetting a password.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  /// Pops with `true` once the user is signed in.
  static Route<bool> route() =>
      MaterialPageRoute(builder: (_) => const SignInScreen());

  /// Opens the sign-in screen, and says whether the user ended up signed in.
  static Future<bool> open(BuildContext context) async =>
      await Navigator.of(context).push(route()) ?? false;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _isBusy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final email = CredentialRules.normaliseEmail(_email.text);
    if (!CredentialRules.isEmail(email) || _password.text.isEmpty) {
      setState(() => _error = 'Enter your email and password.');
      return;
    }
    setState(() {
      _isBusy = true;
      _error = null;
    });
    final problem = await context.read<AuthController>().signIn(
      email,
      _password.text,
    );
    if (!mounted) return;
    if (problem == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _isBusy = false;
        _error = problem.message;
      });
    }
  }

  Future<void> _startCodeFlow(CodePurpose purpose) async {
    final signedIn = await Navigator.of(
      context,
    ).push(EmailCodeScreen.route(purpose, email: _email.text));
    if ((signedIn ?? false) && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final isAvailable = context.select<AuthController, bool>(
      (auth) => auth.isAvailable,
    );

    return AuthScaffold(
      title: 'Sign in',
      message:
          'An account backs up your prayers, streaks and saved texts, and '
          'keeps Sakina Pro with you on any device. Reading and daily worship '
          'never need one.',
      children: [
        if (!isAvailable) ...[
          const Text(
            'Accounts are not available in this version yet.',
            style: AppTypography.bodyMd,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        AuthField(
          controller: _email,
          label: 'Email',
          keyboard: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
        ),
        const SizedBox(height: AppSpacing.sm),
        AuthField(
          controller: _password,
          label: 'Password',
          isSecret: true,
          autofillHints: const [AutofillHints.password],
          action: TextInputAction.done,
          onSubmitted: () => unawaited(_signIn()),
          errorText: _error,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () =>
                unawaited(_startCodeFlow(CodePurpose.resetPassword)),
            child: const Text('Forgot password?'),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        PrimaryButton(
          label: 'Sign in',
          isBusy: _isBusy,
          onPressed: () => unawaited(_signIn()),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('New here?', style: AppTypography.bodyMd),
            TextButton(
              onPressed: () => unawaited(_startCodeFlow(CodePurpose.signUp)),
              child: const Text('Create an account'),
            ),
          ],
        ),
      ],
    );
  }
}
