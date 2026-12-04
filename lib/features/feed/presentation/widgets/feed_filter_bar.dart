import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/features/feed/domain/feed_filter.dart';

class FeedFilterBar extends StatelessWidget {
  const FeedFilterBar({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final FeedFilter selected;
  final ValueChanged<FeedFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: AppSpacing.md),
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          for (final filter in FeedFilter.values)
            FilterPill(
              label: filter.label,
              isSelected: filter == selected,
              onTap: () => onSelected(filter),
            ),
        ],
      ),
    );
  }
}
