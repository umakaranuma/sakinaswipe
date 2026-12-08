import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/app_sheet.dart';
import 'package:sakina_swipe/core/widgets/selection_tile.dart';
import 'package:sakina_swipe/features/onboarding/domain/user_intent.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';

/// Changes which cards lead the "For You" feed.
Future<void> showFocusSheet(BuildContext context) => showAppSheet<void>(
  context,
  builder: (context) {
    final controller = context.read<SettingsController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        const SheetHeader(
          title: 'Your focus',
          message: 'It shapes which cards lead your feed.',
        ),
        for (final intent in UserIntent.values)
          SelectionTile(
            icon: intent.icon,
            title: intent.title,
            subtitle: intent.subtitle,
            isSelected: controller.settings.intent == intent,
            onTap: () {
              controller.setIntent(intent);
              Navigator.of(context).pop();
            },
          ),
      ],
    );
  },
);
