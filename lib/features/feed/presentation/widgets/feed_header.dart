import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/brand_mark.dart';
import 'package:sakina_swipe/features/library/presentation/books_screen.dart';
import 'package:sakina_swipe/features/library/presentation/library_screen.dart';
import 'package:sakina_swipe/features/prayers/application/prayers_controller.dart';
import 'package:sakina_swipe/features/settings/presentation/settings_screen.dart';

/// Top of the home screen: greeting, the next prayer and the main shortcuts.
class FeedHeader extends StatefulWidget {
  const FeedHeader({super.key});

  @override
  State<FeedHeader> createState() => _FeedHeaderState();
}

class _FeedHeaderState extends State<FeedHeader> {
  /// Moves "next prayer" on while the app stays open.
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  void _open(Route<void> route) => unawaited(Navigator.of(context).push(route));

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          const BrandMark(
            size: 40,
            background: AppColors.primary,
            crescent: AppColors.secondaryContainer,
          ),
          Expanded(child: _greeting),
          CircleIconButton(
            icon: Icons.menu_book_outlined,
            tooltip: 'Quran & Duas',
            size: 40,
            onPressed: () => _open(BooksScreen.route()),
          ),
          CircleIconButton(
            icon: Icons.collections_bookmark_outlined,
            tooltip: 'Saved & Adhkar',
            size: 40,
            onPressed: () => _open(LibraryScreen.route()),
          ),
          CircleIconButton(
            icon: Icons.tune,
            tooltip: 'Settings',
            size: 40,
            onPressed: () => _open(SettingsScreen.route()),
          ),
        ],
      ),
    );
  }

  Widget get _greeting {
    final prayers = context.watch<PrayersController>();
    final next = prayers.next;
    final total = prayers.tracked.length;

    final status = switch (next) {
      final prayer? => 'Next: ${prayer.name} · ${prayer.time.format(context)}',
      null when total > 0 => '${prayers.prayedCount} of $total prayed today',
      null => 'Set up your prayers',
    };

    return InkWell(
      onTap: () => _open(LibraryScreen.route(tab: LibraryTab.prayers)),
      borderRadius: AppRadius.sm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Assalamu alaikum',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleSm,
          ),
          Row(
            children: [
              Flexible(
                child: Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySm,
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 16,
                color: AppColors.onSurfaceVariant,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
