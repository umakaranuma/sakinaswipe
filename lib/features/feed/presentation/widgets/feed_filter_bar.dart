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

  static IconData _iconOf(FeedFilter filter) => switch (filter) {
    FeedFilter.forYou => Icons.auto_awesome,
    FeedFilter.anxiety => Icons.spa_outlined,
    FeedFilter.morningEvening => Icons.wb_twilight,
    FeedFilter.gratitude => Icons.favorite_border,
    FeedFilter.forgiveness => Icons.volunteer_activism_outlined,
    FeedFilter.sleep => Icons.bedtime_outlined,
    FeedFilter.travel => Icons.flight_takeoff,
    FeedFilter.focus => Icons.school_outlined,
    FeedFilter.saved => Icons.bookmark_border,
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          for (final filter in FeedFilter.values)
            FilterPill(
              icon: _iconOf(filter),
              label: filter.label,
              isSelected: filter == selected,
              onTap: () => onSelected(filter),
            ),
        ],
      ),
    );
  }
}
