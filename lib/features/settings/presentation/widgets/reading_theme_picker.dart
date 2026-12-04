import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';

class ReadingThemePicker extends StatelessWidget {
  const ReadingThemePicker({
    required this.selected,
    required this.onSelected,
    this.themes = ReadingTheme.values,
    super.key,
  });

  final List<ReadingTheme> themes;
  final ReadingTheme selected;
  final ValueChanged<ReadingTheme> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final theme in themes)
          FilterPill(
            label: theme.label,
            isSelected: theme == selected,
            onTap: () => onSelected(theme),
          ),
      ],
    );
  }
}
