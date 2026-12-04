import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';

/// Layout shared by the onboarding steps: question, explanation, options.
class OnboardingStep extends StatelessWidget {
  const OnboardingStep({
    required this.title,
    required this.subtitle,
    required this.children,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xxl,
        AppSpacing.md,
        AppSpacing.md,
      ),
      children: [
        Text(title, style: AppTypography.headlineMd),
        const SizedBox(height: AppSpacing.xs),
        Text(subtitle, style: AppTypography.bodyMd),
        const SizedBox(height: AppSpacing.md),
        for (final child in children)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: child,
          ),
      ],
    );
  }
}
