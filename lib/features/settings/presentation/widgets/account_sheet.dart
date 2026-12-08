import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/app_sheet.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/auth/application/auth_controller.dart';
import 'package:sakina_swipe/features/auth/data/auth_service.dart';
import 'package:sakina_swipe/features/auth/presentation/auth_feedback.dart';
import 'package:sakina_swipe/features/auth/presentation/email_code_screen.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/backup_row.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/settings_group.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';
import 'package:sakina_swipe/features/subscription/presentation/paywall_screen.dart';
import 'package:sakina_swipe/features/subscription/presentation/plan_summary.dart';
import 'package:sakina_swipe/features/sync/application/sync_controller.dart';

/// The signed-in user's details: plan, backup, password and account deletion.
Future<void> showAccountSheet(BuildContext context) =>
    showAppSheet<void>(context, builder: (_) => const _AccountSheet());

class _AccountSheet extends StatelessWidget {
  const _AccountSheet();

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AuthController>().account;
    final pro = context.watch<ProController>();
    final canBackUp = context.read<SyncController>().isAvailable;
    // Gone for a moment while the sheet closes after deletion.
    if (account == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        SheetHeader(
          leading: Text(account.email[0].toUpperCase()),
          title: 'Your account',
          message: account.email,
        ),
        SettingsGroup(
          children: [
            SettingsRow(
              icon: Icons.workspace_premium_outlined,
              title: pro.isPro ? 'Sakina Pro' : 'Upgrade to Sakina Pro',
              subtitle: pro.status.summary,
              onTap: () =>
                  unawaited(Navigator.of(context).push(PaywallScreen.route())),
            ),
            if (canBackUp) const BackupRow(),
            SettingsRow(
              icon: Icons.lock_outline,
              title: 'Change password',
              subtitle: 'With a code sent to your email',
              onTap: () => unawaited(_changePassword(context, account.email)),
            ),
          ],
        ),
        TextButton.icon(
          onPressed: () => unawaited(_delete(context)),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Delete account'),
        ),
      ],
    );
  }

  Future<void> _changePassword(BuildContext context, String email) async {
    final changed = await Navigator.of(
      context,
    ).push(EmailCodeScreen.route(CodePurpose.resetPassword, email: email));
    if ((changed ?? false) && context.mounted) Navigator.of(context).pop();
  }

  Future<void> _delete(BuildContext context) async {
    final auth = context.read<AuthController>();
    final sync = context.read<SyncController>();
    final navigator = Navigator.of(context);
    // The screen under the sheet, which can still show a message.
    final messengerContext = navigator.context;
    final isConfirmed = await confirmAction(
      context,
      title: 'Delete your account?',
      message:
          'Your account and everything saved to it are removed for good, '
          'from this phone too. An active subscription is not cancelled by '
          'this: cancel it in Google Play first.',
      confirmLabel: 'Delete',
    );
    if (!isConfirmed) return;

    final problem = await auth.deleteAccount();
    if (problem == null) {
      await sync.forget();
      navigator.pop();
    }
    if (!messengerContext.mounted) return;
    showMessage(
      problem == null ? messengerContext : context,
      problem?.message ?? 'Your account was deleted.',
    );
  }
}
