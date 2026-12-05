import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/features/credits/presentation/credit_footer.dart';
import 'package:sakina_swipe/features/duas/domain/dua_book.dart';
import 'package:sakina_swipe/features/duas/domain/dua_credit.dart';
import 'package:sakina_swipe/features/duas/presentation/widgets/dua_entry_panel.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/reading_sheet.dart';

/// Every item of one chapter.
class ChapterScreen extends StatelessWidget {
  const ChapterScreen({required this.book, required this.number, super.key});

  static Route<void> route(DuaBook book, int number) => MaterialPageRoute(
    builder: (_) => ChapterScreen(book: book, number: number),
  );

  final DuaBook book;
  final int number;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>().settings;
    final chapter = book.chapter(number);
    final entries = chapter.entries;

    return Scaffold(
      appBar: AppBar(
        title: Text('Chapter $number'),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_fields),
            tooltip: 'Reading settings',
            onPressed: () => showReadingSheet(context),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: AppSpacing.screen,
          // The title, the entries, then the way onwards.
          itemCount: entries.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text(
                  chapter.title,
                  textAlign: TextAlign.center,
                  style: AppTypography.titleMd,
                ),
              );
            }
            if (index > entries.length) return _footer(context);
            return DuaEntryPanel(
              chapter: chapter,
              entry: entries[index - 1],
              position: index,
              settings: settings,
            );
          },
        ),
      ),
    );
  }

  Widget _footer(BuildContext context) {
    Widget button(IconData icon, String label, int target) => PillButton(
      icon: icon,
      label: label,
      isTonal: true,
      onPressed: () =>
          unawaited(Navigator.of(context).pushReplacement(route(book, target))),
    );

    return Column(
      children: [
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.xs,
          children: [
            if (number > 1) button(Icons.arrow_back, 'Previous', number - 1),
            if (number < book.chapters.length)
              button(Icons.arrow_forward, 'Next chapter', number + 1),
          ],
        ),
        const CreditFooter(line: duaCreditLine),
      ],
    );
  }
}
