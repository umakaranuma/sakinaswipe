import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/selection_tile.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/onboarding/domain/user_intent.dart';
import 'package:sakina_swipe/features/onboarding/presentation/widgets/onboarding_step.dart';
import 'package:sakina_swipe/features/onboarding/presentation/widgets/step_progress.dart';
import 'package:sakina_swipe/features/reminders/domain/reminder.dart';
import 'package:sakina_swipe/features/reminders/presentation/reminder_tile.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/reading_preferences.dart';
import 'package:sakina_swipe/features/subscription/application/pro_controller.dart';
import 'package:sakina_swipe/features/subscription/presentation/paywall_screen.dart';

/// First-run flow: intent, reminders, display preferences.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _stepCount = 3;

  final _pages = PageController();
  int _step = 0;
  UserIntent _intent = UserIntent.calmAnxiety;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    setState(() => _step = step);
    unawaited(
      _pages.animateToPage(
        step,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  Future<void> _finish({required bool keepIntent}) async {
    // Captured first: completing onboarding removes this screen from the tree.
    final navigator = Navigator.of(context);
    final isPro = context.read<ProController>().isPro;
    await context.read<SettingsController>().completeOnboarding(
      intent: keepIntent ? _intent : null,
    );
    if (!isPro) unawaited(navigator.push(PaywallScreen.route()));
  }

  @override
  Widget build(BuildContext context) {
    final isLastStep = _step == _stepCount - 1;

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_step - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: AppSpacing.screen,
                child: Row(
                  children: [
                    StepProgress(current: _step, total: _stepCount),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _finish(keepIntent: false),
                      child: const Text('Skip'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [_intentStep, _reminderStep, _displayStep],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: PrimaryButton(
                  label: isLastStep ? 'Get Started' : 'Continue',
                  onPressed: () =>
                      isLastStep ? _finish(keepIntent: true) : _goTo(_step + 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget get _intentStep => OnboardingStep(
    title: 'What brings you calm today?',
    subtitle:
        'Pick one focus to shape your daily Dua, Adhkar, and Hadith feed. '
        'You can change this anytime.',
    children: [
      for (final intent in UserIntent.values)
        SelectionTile(
          icon: intent.icon,
          title: intent.title,
          subtitle: intent.subtitle,
          badge: intent.isPopular ? 'Popular' : null,
          isSelected: intent == _intent,
          onTap: () => setState(() => _intent = intent),
        ),
    ],
  );

  Widget get _reminderStep => OnboardingStep(
    title: 'When would you like a gentle reminder?',
    subtitle: 'Choose any, or none. You can change them later.',
    children: [
      for (final slot in ReminderSlot.values)
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: ReminderTile(slot: slot),
        ),
    ],
  );

  Widget get _displayStep => const OnboardingStep(
    title: 'How would you like to read?',
    subtitle: 'Choose your text layers and card theme.',
    children: [ReadingPreferences()],
  );
}
