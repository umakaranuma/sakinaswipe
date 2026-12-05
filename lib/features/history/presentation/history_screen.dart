import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/history/application/history_controller.dart';
import 'package:sakina_swipe/features/history/presentation/widgets/activity_calendar.dart';
import 'package:sakina_swipe/features/history/presentation/widgets/day_tile.dart';
import 'package:sakina_swipe/features/history/presentation/widgets/streak_banner.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_feature.dart';
import 'package:sakina_swipe/features/subscription/presentation/pro_gate.dart';

/// Streaks and the past weeks of prayers and Adhkar. A Pro feature.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const HistoryScreen());

  @override
  Widget build(BuildContext context) {
    // Checked here too: Pro can end while the screen is open.
    final isUnlocked = context.watch<ProController>().allows(
      ProFeature.history,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Streaks & history')),
      body: SafeArea(child: isUnlocked ? _history(context) : _locked(context)),
    );
  }

  Widget _history(BuildContext context) {
    final summary = context.watch<HistoryController>().summary;
    final latest = summary.latest(7);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        StreakBanner(summary: summary),
        const SectionHeader(title: 'Last five weeks'),
        ActivityCalendar(days: summary.calendar()),
        const SectionHeader(title: 'Recent days'),
        if (latest.isEmpty)
          const Text(
            'Tick a prayer or recite a dhikr and it will appear here.',
            style: AppTypography.bodyMd,
          ),
        for (final day in latest)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: DayTile(day: day, today: summary.today),
          ),
        const SizedBox(height: AppSpacing.xs),
        const Text(
          'Your history is kept on this phone only.',
          textAlign: TextAlign.center,
          style: AppTypography.bodySm,
        ),
      ],
    );
  }

  Widget _locked(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const EmptyState(
        icon: Icons.lock_outline,
        title: 'Part of Sakina Pro',
        message: 'See your streaks and the past weeks.',
      ),
      PillButton(
        label: 'View plans',
        onPressed: () => ensurePro(context, ProFeature.history),
      ),
    ],
  );
}
