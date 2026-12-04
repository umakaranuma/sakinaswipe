import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/features/onboarding/domain/user_intent.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';

/// Changes which cards lead the "For You" feed.
class FocusPicker extends StatelessWidget {
  const FocusPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SettingsController>();

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final intent in UserIntent.values)
          FilterPill(
            label: intent.title,
            isSelected: controller.settings.intent == intent,
            onTap: () => controller.setIntent(intent),
          ),
      ],
    );
  }
}
