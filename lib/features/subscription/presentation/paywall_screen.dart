import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/config/app_config.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/auth/application/auth_controller.dart';
import 'package:sakina_swipe/features/auth/presentation/sign_in_screen.dart';
import 'package:sakina_swipe/features/credits/presentation/open_link.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_feature.dart';
import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';
import 'package:sakina_swipe/features/subscription/presentation/purchase_feedback.dart';
import 'package:sakina_swipe/features/subscription/presentation/widgets/benefit_list.dart';
import 'package:sakina_swipe/features/subscription/presentation/widgets/membership_card.dart';
import 'package:sakina_swipe/features/subscription/presentation/widgets/plan_tile.dart';
import 'package:sakina_swipe/features/subscription/presentation/widgets/test_mode_note.dart';

/// Sakina Pro offer. Always dismissible: daily worship stays free.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({this.highlight, super.key});

  /// The locked feature that led here.
  final ProFeature? highlight;

  static Route<void> route({ProFeature? highlight}) => MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => PaywallScreen(highlight: highlight),
  );

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  late final ProController _pro = context.read<ProController>();
  late final Future<List<SubscriptionPlan>> _plans = _pro.loadPlans();
  String? _selectedId;
  bool _isBusy = false;

  Future<void> _run(Future<PurchaseOutcome> Function() action) async {
    setState(() => _isBusy = true);
    final outcome = await action();
    if (!mounted) return;
    setState(() => _isBusy = false);

    if (outcome.message case final message?) showMessage(context, message);
    if (outcome == PurchaseOutcome.success) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final status = context.watch<ProController>().status;

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder(
          future: _plans,
          builder: (context, snapshot) {
            final plans = snapshot.data ?? const <SubscriptionPlan>[];
            final selected =
                plans.where((plan) => plan.id == _selectedId).firstOrNull ??
                plans.firstOrNull;

            return Column(
              children: [
                _header,
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: [
                      ..._pitch,
                      if (status.isPro)
                        MembershipCard(status: status)
                      else
                        ..._offer(snapshot, selected),
                    ],
                  ),
                ),
                if (!status.isPro) _footer(selected),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget get _header => Padding(
    padding: AppSpacing.screen,
    child: Align(
      alignment: Alignment.centerLeft,
      child: CircleIconButton(
        icon: Icons.close,
        tooltip: 'Close',
        onPressed: () => Navigator.of(context).pop(),
      ),
    ),
  );

  List<Widget> get _pitch => [
    const Align(
      alignment: Alignment.centerLeft,
      child: TagLabel(label: 'SAKINA PRO', dotColor: AppColors.secondary),
    ),
    const SizedBox(height: AppSpacing.sm),
    const Text('Carry peace into every day', style: AppTypography.headlineMd),
    const SizedBox(height: AppSpacing.xs),
    const Text(
      'The Quran, duas, prayers, reminders, recitations and sharing stay free. '
      'Pro adds these extras.',
      style: AppTypography.bodyMd,
    ),
    const SizedBox(height: AppSpacing.sm),
    BenefitList(
      highlight: widget.highlight,
      features: [
        for (final feature in ProFeature.values)
          if (feature.isOfferedOn(defaultTargetPlatform)) feature,
      ],
    ),
    const SizedBox(height: AppSpacing.md),
  ];

  List<Widget> _offer(
    AsyncSnapshot<List<SubscriptionPlan>> snapshot,
    SubscriptionPlan? selected,
  ) {
    final plans = snapshot.data;
    return [
      if (_pro.billing.isTest) ...[
        TestModeNote(mode: _pro.billing),
        const SizedBox(height: AppSpacing.sm),
      ],
      if (snapshot.hasError)
        const Text(
          'Plans could not be loaded. Please try again later.',
          style: AppTypography.bodyMd,
        )
      else if (plans != null && plans.isEmpty)
        const Text('No plans are on offer yet.', style: AppTypography.bodyMd),
      for (final plan in plans ?? const <SubscriptionPlan>[])
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: PlanTile(
            plan: plan,
            isSelected: plan.id == selected?.id,
            onTap: () => setState(() => _selectedId = plan.id),
          ),
        ),
      if (selected?.terms case final terms?)
        Text(terms, textAlign: TextAlign.center, style: AppTypography.bodySm),
    ];
  }

  Widget _footer(SubscriptionPlan? selected) {
    final isSignedIn = context.watch<AuthController>().isSignedIn;

    Widget link(String label, VoidCallback? onPressed) => TextButton(
      onPressed: onPressed,
      child: Text(label, style: AppTypography.bodySm),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Column(
        children: [
          if (!isSignedIn)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(
                'Sign in or create a free account to subscribe, so Sakina '
                'Pro stays with you on every device.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySm,
              ),
            ),
          PrimaryButton(
            label: isSignedIn
                ? selected?.callToAction ?? 'Continue'
                : 'Sign in to continue',
            isBusy: _isBusy,
            onPressed: !isSignedIn
                ? () => unawaited(SignInScreen.open(context))
                : selected == null
                ? null
                : () => _run(() => _pro.purchase(selected)),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              link(
                'Terms',
                () => unawaited(openLink(context, AppConfig.termsUrl)),
              ),
              link(
                'Privacy',
                () => unawaited(openLink(context, AppConfig.privacyPolicyUrl)),
              ),
              link(
                'Restore purchases',
                _isBusy ? null : () => _run(_pro.restore),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
