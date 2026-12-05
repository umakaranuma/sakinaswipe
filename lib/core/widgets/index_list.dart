import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';

/// The table of contents of a book: a search box over a long list of tiles.
class IndexList extends StatelessWidget {
  const IndexList({
    required this.search,
    required this.tiles,
    required this.emptyMessage,
    required this.footer,
    this.banner,
    this.filters,
    super.key,
  });

  final Widget search;

  /// Shown above the search box, e.g. "continue reading".
  final Widget? banner;

  /// Shown below the search box.
  final Widget? filters;
  final List<Widget> tiles;
  final String emptyMessage;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    // Keys keep the search box's text and focus when its neighbours come and go.
    Widget slot(String key, Widget child) => Padding(
      key: ValueKey(key),
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: child,
    );

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (banner case final banner?) slot('banner', banner),
                slot('search', search),
                if (filters case final filters?) slot('filters', filters),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: AppSpacing.screen,
          sliver: SliverList.separated(
            itemCount: tiles.length,
            itemBuilder: (_, position) => tiles[position],
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
          ),
        ),
        if (tiles.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd,
              ),
            ),
          ),
        SliverToBoxAdapter(child: footer),
      ],
    );
  }
}
