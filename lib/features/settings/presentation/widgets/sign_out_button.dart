import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/auth/application/auth_controller.dart';
import 'package:sakina_swipe/features/auth/presentation/auth_feedback.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';
import 'package:sakina_swipe/features/sync/application/sync_controller.dart';

/// The last thing on the settings screen, for signed-in users only.
class SignOutButton extends StatelessWidget {
  const SignOutButton({super.key});

  /// How long signing out waits for the last changes to be backed up.
  static const _backupWait = Duration(seconds: 10);

  @override
  Widget build(BuildContext context) {
    final isSignedIn = context.watch<AuthController>().isSignedIn;
    if (!isSignedIn) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: OutlinedButton.icon(
        onPressed: () => unawaited(_signOut(context)),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: const StadiumBorder(),
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.outlineVariant),
          backgroundColor: AppColors.surfaceCard,
          textStyle: AppTypography.labelLg,
        ),
        icon: const Icon(Icons.logout),
        label: const Text('Sign out'),
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthController>();
    final sync = context.read<SyncController>();
    final messenger = Navigator.of(context).context;
    final isConfirmed = await confirmAction(
      context,
      icon: Icons.logout,
      title: 'Sign out?',
      message: context.read<ProController>().isPro
          ? 'Your data and Sakina Pro leave this phone, and come back when you '
                'sign in again.'
          : 'Your data is saved to your account and comes back when you sign '
                'in again.',
      confirmLabel: 'Yes, sign out',
    );
    if (!isConfirmed) return;

    final isBackedUp = await sync.syncNow().timeout(
      _backupWait,
      onTimeout: () => false,
    );
    final problem = await auth.signOut();
    // Only what is safely in the account may leave the phone.
    if (problem == null && isBackedUp) await sync.forget();
    if (!messenger.mounted) return;
    showMessage(
      messenger,
      problem?.message ??
          (isBackedUp
              ? 'Signed out.'
              : 'Signed out. Your latest changes are not backed up yet, so your '
                    'data stays on this phone.'),
    );
  }
}
