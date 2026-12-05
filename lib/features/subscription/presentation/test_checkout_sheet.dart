import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/features/subscription/data/local_test_subscription_service.dart';
import 'package:sakina_swipe/features/subscription/domain/subscription_plan.dart';

/// The pretend checkout of development builds: the tester picks how the
/// payment ends. Dismissing it cancels.
Future<TestCheckoutResult> showTestCheckout(
  BuildContext context,
  SubscriptionPlan plan,
) async {
  final result = await showModalBottomSheet<TestCheckoutResult>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _TestCheckoutSheet(plan),
  );
  return result ?? TestCheckoutResult.cancelled;
}

class _TestCheckoutSheet extends StatelessWidget {
  const _TestCheckoutSheet(this.plan);

  final SubscriptionPlan plan;

  @override
  Widget build(BuildContext context) {
    void finish(TestCheckoutResult result) => Navigator.of(context).pop(result);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            const Center(child: TagLabel(label: 'TEST PAYMENT')),
            Text(
              plan.priceLabel,
              textAlign: TextAlign.center,
              style: AppTypography.headlineMd,
            ),
            const Text(
              'No money is charged. Choose how this payment should end.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd,
            ),
            const SizedBox(height: AppSpacing.xs),
            PrimaryButton(
              label: 'Pay successfully',
              icon: Icons.check_circle_outline,
              onPressed: () => finish(TestCheckoutResult.paid),
            ),
            OutlinedButton(
              onPressed: () => finish(TestCheckoutResult.declined),
              child: const Text('Decline the card'),
            ),
            TextButton(
              onPressed: () => finish(TestCheckoutResult.cancelled),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
