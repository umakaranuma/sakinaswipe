import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/auth/application/auth_controller.dart';
import 'package:sakina_swipe/features/auth/presentation/auth_feedback.dart';
import 'package:sakina_swipe/features/auth/presentation/sign_in_screen.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/settings_group.dart';

/// Who is signed in, with sign-out and account deletion.
class AccountSection extends StatelessWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AuthController>().account;

    return SettingsGroup(
      children: [
        if (account == null)
          SettingsRow(
            icon: Icons.account_circle_outlined,
            title: 'Sign in or create an account',
            subtitle: 'Needed to buy Sakina Pro',
            onTap: () => unawaited(SignInScreen.open(context)),
          )
        else ...[
          ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: Text(account.email),
            subtitle: const Text('Signed in'),
          ),
          SettingsRow(
            icon: Icons.logout,
            title: 'Sign out',
            onTap: () => unawaited(_signOut(context)),
          ),
          SettingsRow(
            icon: Icons.delete_outline,
            title: 'Delete account',
            onTap: () => unawaited(_delete(context)),
          ),
        ],
      ],
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final problem = await context.read<AuthController>().signOut();
    if (!context.mounted) return;
    showMessage(context, problem?.message ?? 'Signed out.');
  }

  Future<void> _delete(BuildContext context) async {
    final auth = context.read<AuthController>();
    final isConfirmed = await confirmAction(
      context,
      title: 'Delete your account?',
      message:
          'Your account is removed for good. An active subscription is not '
          'cancelled by this: cancel it in Google Play first.',
      confirmLabel: 'Delete',
    );
    if (!isConfirmed) return;

    final problem = await auth.deleteAccount();
    if (!context.mounted) return;
    showMessage(context, problem?.message ?? 'Your account was deleted.');
  }
}
