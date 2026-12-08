import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/app_sheet.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/reading_preferences.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/text_size_control.dart';

/// Text size, layers and theme, adjustable without leaving what is being read.
Future<void> showReadingSheet(BuildContext context) => showAppSheet<void>(
  context,
  builder: (_) => const Column(
    spacing: AppSpacing.sm,
    children: [TextSizeControl(), ReadingPreferences()],
  ),
);
