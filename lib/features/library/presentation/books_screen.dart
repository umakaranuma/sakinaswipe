import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/segmented_tabs.dart';
import 'package:sakina_swipe/features/duas/presentation/dua_book_tab.dart';
import 'package:sakina_swipe/features/quran/presentation/quran_tab.dart';

/// "Quran & Duas": the books that can be read from beginning to end.
class BooksScreen extends StatelessWidget {
  const BooksScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const BooksScreen());

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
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
          title: const Text('Quran & Duas'),
        ),
        body: const SafeArea(
          child: Column(
            children: [
              Padding(
                padding: AppSpacing.screen,
                child: SegmentedTabs(labels: ['Quran', 'All Duas']),
              ),
              Expanded(child: TabBarView(children: [QuranTab(), DuaBookTab()])),
            ],
          ),
        ),
      ),
    );
  }
}
