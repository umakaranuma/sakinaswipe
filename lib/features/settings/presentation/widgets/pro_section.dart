import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/credits/data/link_opener.dart';
import 'package:sakina_swipe/features/daily_widget/application/daily_widget_sync.dart';
import 'package:sakina_swipe/features/history/presentation/history_screen.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/settings_group.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_feature.dart';
import 'package:sakina_swipe/features/subscription/presentation/paywall_screen.dart';
import 'package:sakina_swipe/features/subscription/presentation/pro_gate.dart';
import 'package:sakina_swipe/features/subscription/presentation/purchase_feedback.dart';
import 'package:sakina_swipe/features/subscription/presentation/widgets/membership_card.dart';
import 'package:sakina_swipe/features/subscription/presentation/widgets/pro_badge.dart';
import 'package:sakina_swipe/features/subscription/presentation/widgets/test_mode_note.dart';

/// Membership, the Pro features, and the controls of the subscription.
class ProSection extends StatelessWidget {
  const ProSection({super.key});

  @override
  Widget build(BuildContext context) {
    final pro = context.watch<ProController>();
    final managementUrl = pro.status.managementUrl;

    Widget marker(ProFeature feature) => pro.allows(feature)
        ? const Icon(Icons.chevron_right)
        : const ProBadge();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        MembershipCard(
          status: pro.status,
          onTap: pro.isPro
              ? null
              : () => Navigator.of(context).push(PaywallScreen.route()),
        ),
        if (pro.billing.isTest) TestModeNote(mode: pro.billing),
        SettingsGroup(
          children: [
            SettingsRow(
              icon: Icons.local_fire_department_outlined,
              title: 'Streaks & history',
              trailing: marker(ProFeature.history),
              onTap: () => unawaited(_openHistory(context)),
            ),
            if (ProFeature.dailyWidget.isOfferedOn(defaultTargetPlatform))
              SettingsRow(
                icon: Icons.widgets_outlined,
                title: 'Add the daily dua widget',
                trailing: marker(ProFeature.dailyWidget),
                onTap: () => unawaited(_addWidget(context)),
              ),
            if (managementUrl != null)
              SettingsRow(
                icon: Icons.manage_accounts_outlined,
                title: 'Manage subscription',
                onTap: () => unawaited(_manage(context, managementUrl)),
              ),
            SettingsRow(
              icon: Icons.restore,
              title: 'Restore purchases',
              onTap: () => unawaited(_restore(context)),
            ),
            if (pro.canEndTestSubscription)
              SettingsRow(
                icon: Icons.science_outlined,
                title: 'End test subscription',
                onTap: () => unawaited(pro.endTestSubscription()),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _openHistory(BuildContext context) async {
    if (!await ensurePro(context, ProFeature.history)) return;
    if (context.mounted) {
      await Navigator.of(context).push(HistoryScreen.route());
    }
  }

  Future<void> _addWidget(BuildContext context) async {
    if (!await ensurePro(context, ProFeature.dailyWidget)) return;
    if (!context.mounted) return;
    // Where the launcher can be asked, it shows its own confirmation.
    final asked = await context.read<DailyWidgetSync>().pin();
    if (!asked && context.mounted) {
      showMessage(
        context,
        'Long-press your home screen, choose Widgets, then Sakina Swipe.',
      );
    }
  }

  Future<void> _manage(BuildContext context, String url) async {
    final opened = await context.read<LinkOpener>().open(url);
    if (!opened && context.mounted) showMessage(context, 'Could not open $url');
  }

  Future<void> _restore(BuildContext context) async {
    final outcome = await context.read<ProController>().restore();
    if (!context.mounted) return;
    if (outcome.message case final message?) showMessage(context, message);
  }
}
