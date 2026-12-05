import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_feature.dart';
import 'package:sakina_swipe/features/subscription/presentation/pro_gate.dart';

/// Every reading theme. Locked ones offer Sakina Pro when tapped.
class ReadingThemePicker extends StatelessWidget {
  const ReadingThemePicker({
    required this.selected,
    required this.onSelected,
    this.isScrollable = false,
    super.key,
  });

  final ReadingTheme selected;
  final ValueChanged<ReadingTheme> onSelected;

  /// Keeps the themes on one line that scrolls sideways.
  final bool isScrollable;

  @override
  Widget build(BuildContext context) {
    final canUsePro = context.watch<ProController>().allows(ProFeature.themes);
    final pills = [
      for (final theme in ReadingTheme.values)
        FilterPill(
          label: theme.label,
          icon: theme.isPro && !canUsePro ? Icons.lock_outline : null,
          isSelected: theme == selected,
          onTap: () => unawaited(_select(context, theme)),
        ),
    ];

    if (isScrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: AppSpacing.xs,
          children: [
            for (final (index, pill) in pills.indexed)
              index == selected.index ? _BroughtIntoView(child: pill) : pill,
          ],
        ),
      );
    }
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: pills,
    );
  }

  Future<void> _select(BuildContext context, ReadingTheme theme) async {
    if (theme.isPro && !await ensurePro(context, ProFeature.themes)) return;
    if (context.mounted) onSelected(theme);
  }
}

/// Scrolls to its child when it appears, so the chosen theme is never off the
/// end of the line.
class _BroughtIntoView extends StatefulWidget {
  const _BroughtIntoView({required this.child});

  final Widget child;

  @override
  State<_BroughtIntoView> createState() => _BroughtIntoViewState();
}

class _BroughtIntoViewState extends State<_BroughtIntoView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(Scrollable.ensureVisible(context, alignment: 0.5));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
