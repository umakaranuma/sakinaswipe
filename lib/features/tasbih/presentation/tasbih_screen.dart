import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/content_catalog.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/tasbih/domain/tasbih_phrase.dart';
import 'package:sakina_swipe/features/tasbih/presentation/widgets/tasbih_dial.dart';

/// Counts a dhikr, as often as the user likes. Free for everyone.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const TasbihScreen());

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  TasbihPhrase _phrase = TasbihPhrase.subhanAllah;

  @override
  Widget build(BuildContext context) {
    final card = context.read<ContentCatalog>().byIds([_phrase.cardId]).single;
    final count = context.watch<DailyProgressController>().tallyOf(card);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasbih'),
        actions: [
          IconButton(
            icon: const Icon(Icons.restart_alt),
            tooltip: 'Start over',
            onPressed: count == 0
                ? null
                : () => unawaited(_startOver(context, card)),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final phrase in TasbihPhrase.values)
                  FilterPill(
                    label: phrase.label,
                    isSelected: phrase == _phrase,
                    onTap: () => setState(() => _phrase = phrase),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              card.arabic,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: AppTypography.arabicDisplay,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              card.translation,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd,
            ),
            const SizedBox(height: AppSpacing.xl),
            Center(
              child: TasbihDial(
                count: count,
                round: card.repeatCount,
                onTap: () => unawaited(_count(context, card)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _count(BuildContext context, ContentCard card) async {
    final progress = context.read<DailyProgressController>();
    final completesRound = (progress.tallyOf(card) + 1) % card.repeatCount == 0;
    unawaited(
      completesRound
          ? HapticFeedback.mediumImpact()
          : HapticFeedback.selectionClick(),
    );
    await progress.tally(card);
  }

  Future<void> _startOver(BuildContext context, ContentCard card) async {
    final progress = context.read<DailyProgressController>();
    final isConfirmed = await confirmAction(
      context,
      icon: Icons.restart_alt,
      title: 'Start this count over?',
      message: "Today's count of ${_phrase.label} goes back to zero.",
      confirmLabel: 'Start over',
    );
    if (isConfirmed) await progress.resetTally(card);
  }
}
