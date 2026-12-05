import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/reading_preferences.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/text_size_control.dart';

/// Text size, layers and theme, adjustable without leaving what is being read.
Future<void> showReadingSheet(BuildContext context) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Column(
        spacing: AppSpacing.sm,
        children: [TextSizeControl(), ReadingPreferences()],
      ),
    ),
  ),
);
