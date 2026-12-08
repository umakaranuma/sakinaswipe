import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/auth/application/auth_controller.dart';
import 'package:sakina_swipe/features/auth/data/auth_service.dart';
import 'package:sakina_swipe/features/auth/domain/auth_problem.dart';
import 'package:sakina_swipe/features/auth/domain/credential_rules.dart';
import 'package:sakina_swipe/features/auth/presentation/auth_feedback.dart';
import 'package:sakina_swipe/features/auth/presentation/widgets/auth_field.dart';
import 'package:sakina_swipe/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:sakina_swipe/features/auth/presentation/widgets/resend_code_button.dart';

enum _Step { email, code, password }

/// Creating an account and resetting a password are the same three steps:
/// give an email, enter the code sent to it, choose a password.
class EmailCodeScreen extends StatefulWidget {
  const EmailCodeScreen({required this.purpose, this.email = '', super.key});

  final CodePurpose purpose;

  /// What the user had already typed.
  final String email;

  /// Pops with `true` once the account is complete and signed in.
  static Route<bool> route(CodePurpose purpose, {String email = ''}) =>
      MaterialPageRoute(
        builder: (_) => EmailCodeScreen(purpose: purpose, email: email),
      );

  @override
  State<EmailCodeScreen> createState() => _EmailCodeScreenState();
}

class _EmailCodeScreenState extends State<EmailCodeScreen> {
  late final AuthController _auth = context.read<AuthController>();
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  _Step _step = _Step.email;
  String? _error;
  bool _isBusy = false;
  bool _isDone = false;
  late final bool _wasSignedIn;

  bool get _isSignUp => widget.purpose == CodePurpose.signUp;

  @override
  void initState() {
    super.initState();
    _wasSignedIn = _auth.isSignedIn;
  }

  @override
  void dispose() {
    for (final controller in [_email, _code, _password, _confirmation]) {
      controller.dispose();
    }
    super.dispose();
  }

  String get _address => CredentialRules.normaliseEmail(_email.text);

  /// Runs [action] behind the busy state, showing what stopped it.
  Future<void> _run(Future<AuthProblem?> Function() action) async {
    setState(() {
      _isBusy = true;
      _error = null;
    });
    final problem = await action();
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      _error = problem?.message;
    });
  }

  Future<void> _sendCode() async {
    if (!CredentialRules.isEmail(_email.text)) {
      setState(() => _error = 'Enter a valid email address.');
      return;
    }
    await _run(() async {
      final problem = await _auth.sendCode(_address, widget.purpose);
      if (problem == null && mounted) setState(() => _step = _Step.code);
      return problem;
    });
  }

  Future<void> _resendCode() async {
    final problem = await _auth.sendCode(_address, widget.purpose);
    if (!mounted) return;
    showMessage(context, problem?.message ?? 'We sent a new code.');
  }

  Future<void> _verifyCode() async {
    if (!CredentialRules.isCode(_code.text)) {
      setState(
        () => _error = 'Enter the ${CredentialRules.codeLength} digits.',
      );
      return;
    }
    await _run(() async {
      final problem = await _auth.verifyCode(
        _address,
        _code.text.trim(),
        widget.purpose,
      );
      if (problem == null && mounted) setState(() => _step = _Step.password);
      return problem;
    });
  }

  Future<void> _savePassword() async {
    final problem = CredentialRules.passwordProblem(_password.text);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    if (_password.text != _confirmation.text) {
      setState(() => _error = 'The two passwords differ.');
      return;
    }
    await _run(() async {
      final problem = await _auth.setPassword(_password.text);
      if (problem == null) {
        _isDone = true;
        if (mounted) Navigator.of(context).pop(true);
      }
      return problem;
    });
  }

  /// The code signed the user in. Without a password the account is not
  /// finished, so leaving now must not leave a half-made session behind. A
  /// user who was already signed in, changing their password, stays so.
  void _onPop(bool didPop, Object? result) {
    final isHalfMade = _step == _Step.password && !_isDone && !_wasSignedIn;
    if (didPop && isHalfMade) {
      unawaited(_auth.signOut());
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(onPopInvokedWithResult: _onPop, child: _form);
  }

  Widget get _form {
    return AuthScaffold(
      title: switch (_step) {
        _Step.email =>
          _isSignUp ? 'Create your account' : 'Reset your password',
        _Step.code => 'Check your email',
        _Step.password =>
          _isSignUp ? 'Choose a password' : 'Choose a new password',
      },
      message: switch (_step) {
        _Step.email =>
          'We will email you a ${CredentialRules.codeLength}-digit code to '
              'confirm that the address is yours.',
        _Step.code =>
          'If $_address can receive email, a ${CredentialRules.codeLength}-digit '
              'code is on its way. Check the spam folder too.',
        _Step.password =>
          'Your email is confirmed. Use at least '
              '${CredentialRules.minPasswordLength} characters, with letters '
              'and numbers.',
      },
      children: switch (_step) {
        _Step.email => _emailStep,
        _Step.code => _codeStep,
        _Step.password => _passwordStep,
      },
    );
  }

  List<Widget> get _emailStep => [
    AuthField(
      controller: _email,
      label: 'Email',
      keyboard: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      autofocus: true,
      action: TextInputAction.done,
      onSubmitted: () => unawaited(_sendCode()),
      errorText: _error,
    ),
    const SizedBox(height: AppSpacing.md),
    PrimaryButton(
      label: 'Send code',
      isBusy: _isBusy,
      onPressed: () => unawaited(_sendCode()),
    ),
  ];

  List<Widget> get _codeStep => [
    AuthField(
      controller: _code,
      label: 'Code',
      keyboard: TextInputType.number,
      autofillHints: const [AutofillHints.oneTimeCode],
      maxLength: CredentialRules.codeLength,
      digitsOnly: true,
      autofocus: true,
      action: TextInputAction.done,
      onSubmitted: () => unawaited(_verifyCode()),
      errorText: _error,
    ),
    const SizedBox(height: AppSpacing.md),
    PrimaryButton(
      label: 'Verify',
      isBusy: _isBusy,
      onPressed: () => unawaited(_verifyCode()),
    ),
    const SizedBox(height: AppSpacing.xs),
    Wrap(
      alignment: WrapAlignment.spaceBetween,
      children: [
        TextButton(
          onPressed: () => setState(() {
            _step = _Step.email;
            _error = null;
            _code.clear();
          }),
          child: const Text('Change email'),
        ),
        ResendCodeButton(onResend: _resendCode),
      ],
    ),
  ];

  List<Widget> get _passwordStep => [
    AuthField(
      controller: _password,
      label: _isSignUp ? 'Password' : 'New password',
      isSecret: true,
      autofillHints: const [AutofillHints.newPassword],
      autofocus: true,
    ),
    const SizedBox(height: AppSpacing.sm),
    AuthField(
      controller: _confirmation,
      label: 'Repeat the password',
      isSecret: true,
      autofillHints: const [AutofillHints.newPassword],
      action: TextInputAction.done,
      onSubmitted: () => unawaited(_savePassword()),
      errorText: _error,
    ),
    const SizedBox(height: AppSpacing.md),
    PrimaryButton(
      label: _isSignUp ? 'Create account' : 'Save new password',
      isBusy: _isBusy,
      onPressed: () => unawaited(_savePassword()),
    ),
    const SizedBox(height: AppSpacing.sm),
    const Text(
      'You will stay signed in on this device.',
      textAlign: TextAlign.center,
      style: AppTypography.bodySm,
    ),
  ];
}
