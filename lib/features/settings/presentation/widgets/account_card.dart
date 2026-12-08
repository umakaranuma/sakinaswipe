import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/disc_tile.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/auth/application/auth_controller.dart';
import 'package:sakina_swipe/features/auth/presentation/sign_in_screen.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/account_sheet.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';

/// Who is using the app, at the top of the settings. Opens the account
/// details, or signing in.
class AccountCard extends StatelessWidget {
  const AccountCard({super.key});

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AuthController>().account;
    final isPro = context.watch<ProController>().isPro;

    return SurfaceCard(
      borderRadius: AppRadius.lg,
      onTap: () => unawaited(
        account == null
            ? SignInScreen.open(context)
            : showAccountSheet(context),
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          if (account == null)
            const TintedDisc(child: Icon(Icons.person_outline))
          else
            TintedDisc.text(account.email[0].toUpperCase()),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account?.email ?? 'Sign in or create an account',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSm,
                ),
                Text(
                  account == null
                      ? 'Back up your data and buy Sakina Pro'
                      : isPro
                      ? 'Sakina Pro member'
                      : 'Free plan · Manage account',
                  style: AppTypography.bodySm,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
