import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';

/// One block of a long reading list, in the user's reading theme.
class ReadingPanel extends StatelessWidget {
  const ReadingPanel({required this.theme, required this.child, super.key});

  final ReadingTheme theme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xxs,
        AppSpacing.md,
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: AppRadius.md,
        border: Border.all(color: theme.border),
      ),
      child: child,
    );
  }
}
