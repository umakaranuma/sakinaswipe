import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/subscription/data/subscription_service.dart';
import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';
import 'package:sakina_swipe/features/subscription/presentation/purchase_feedback.dart';
import 'package:sakina_swipe/features/subscription/presentation/widgets/benefit_list.dart';
import 'package:sakina_swipe/features/subscription/presentation/widgets/plan_tile.dart';

/// Sakina Pro offer. Always dismissible: the core feed stays free.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  static Route<void> route() => MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => const PaywallScreen(),
  );

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  late final SubscriptionService _service = context.read<SubscriptionService>();
  late final Future<List<SubscriptionPlan>> _plans = _service.loadPlans();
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
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder(
          future: _plans,
          builder: (context, snapshot) {
            final plans = snapshot.data ?? const <SubscriptionPlan>[];
            final selected = plans.isEmpty
                ? null
                : plans.firstWhere(
                    (plan) => plan.id == _selectedId,
                    orElse: () => plans.first,
                  );

            return Column(
              children: [
                _header,
                Expanded(child: _offer(plans, selected, snapshot.hasError)),
                _footer(selected),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget get _header => Padding(
    padding: AppSpacing.screen,
    child: Row(
      children: [
        CircleIconButton(
          icon: Icons.close,
          tooltip: 'Close',
          onPressed: () => Navigator.of(context).pop(),
        ),
        const Spacer(),
        TextButton(
          onPressed: _isBusy ? null : () => _run(_service.restore),
          child: const Text('Restore'),
        ),
      ],
    ),
  );

  Widget _offer(
    List<SubscriptionPlan> plans,
    SubscriptionPlan? selected,
    bool hasError,
  ) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: TagLabel(label: 'SAKINA PRO', dotColor: AppColors.secondary),
        ),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'Carry peace into every day',
          style: AppTypography.headlineMd,
        ),
        const SizedBox(height: AppSpacing.xs),
        const Text(
          'Unlock all mood packs, offline audio recitations, and custom '
          'themes.',
          style: AppTypography.bodyMd,
        ),
        const SizedBox(height: AppSpacing.md),
        const BenefitList(
          benefits: [
            'Full mood & situational Dua packs',
            'Offline audio recitations & Adhkar routines',
            'Warm parchment & midnight calm themes',
            'Home-screen widgets & daily streaks',
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        if (hasError)
          const Text(
            'Plans could not be loaded. Please try again later.',
            style: AppTypography.bodyMd,
          ),
        for (final plan in plans)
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
      ],
    );
  }

  Widget _footer(SubscriptionPlan? selected) {
    Widget link(String label, VoidCallback? onPressed) => TextButton(
      onPressed: onPressed,
      child: Text(label, style: AppTypography.bodySm),
    );

    void legalPending() =>
        showMessage(context, 'This page will be published before release.');

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Column(
        children: [
          PrimaryButton(
            label: selected?.callToAction ?? 'Continue',
            isBusy: _isBusy,
            onPressed: selected == null
                ? null
                : () => _run(() => _service.purchase(selected)),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              link('Terms', legalPending),
              link('Privacy', legalPending),
              link(
                'Restore Purchases',
                _isBusy ? null : () => _run(_service.restore),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
