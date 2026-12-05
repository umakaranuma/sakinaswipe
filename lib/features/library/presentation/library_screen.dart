import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/segmented_tabs.dart';
import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/library/presentation/widgets/daily_routines_tab.dart';
import 'package:sakina_swipe/features/library/presentation/widgets/prayers_tab.dart';
import 'package:sakina_swipe/features/library/presentation/widgets/saved_cards_tab.dart';

/// The pages of the library, in tab order.
enum LibraryTab {
  saved('Saved'),
  routines('Routines'),
  prayers('Prayers');

  const LibraryTab(this.label);

  final String label;
}

/// "Saved & Adhkar": bookmarks, the daily routines and today's prayers.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({this.initialTab = LibraryTab.saved, super.key});

  static Route<void> route({LibraryTab tab = LibraryTab.saved}) =>
      MaterialPageRoute(builder: (_) => LibraryScreen(initialTab: tab));

  final LibraryTab initialTab;

  @override
  Widget build(BuildContext context) {
    final audio = context.read<RecitationController>();

    // Leaving the library also leaves its play buttons, so stop the sound.
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) unawaited(audio.stop());
      },
      child: _content(context),
    );
  }

  Widget _content(BuildContext context) {
    return DefaultTabController(
      length: LibraryTab.values.length,
      initialIndex: initialTab.index,
      child: Scaffold(
        appBar: AppBar(
          leading: Center(
            child: CircleIconButton(
              icon: Icons.arrow_back,
              tooltip: 'Back',
              size: 40,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          title: const Text('Saved & Adhkar'),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: AppSpacing.screen,
                child: SegmentedTabs(
                  labels: [for (final tab in LibraryTab.values) tab.label],
                ),
              ),
              const Expanded(
                child: TabBarView(
                  children: [SavedCardsTab(), DailyRoutinesTab(), PrayersTab()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
