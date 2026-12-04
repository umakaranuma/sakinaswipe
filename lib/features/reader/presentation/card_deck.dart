import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/features/audio/application/recitation_controller.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/reader/presentation/widgets/card_action_bar.dart';
import 'package:sakina_swipe/features/reader/presentation/widgets/remembrance_card.dart';
import 'package:sakina_swipe/features/reader/presentation/widgets/repetition_ring.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/routines/domain/active_routine.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';

/// Vertical swipe deck with the action bar for the visible card.
///
/// Used by the feed, the routine player and the single-card view.
class CardDeck extends StatefulWidget {
  const CardDeck({
    required this.cards,
    this.routine,
    this.initialIndex = 0,
    super.key,
  }) : assert(cards.length > 0, 'A deck needs at least one card');

  final List<ContentCard> cards;

  /// Set when the deck plays one routine. Every card then gets a counter and
  /// finishing it advances to the next one.
  final RoutineKind? routine;

  final int initialIndex;

  @override
  State<CardDeck> createState() => _CardDeckState();
}

class _CardDeckState extends State<CardDeck> {
  static const _turnDuration = Duration(milliseconds: 320);
  static const _autoAdvanceDelay = Duration(milliseconds: 500);

  late final PageController _pages = PageController(
    initialPage: widget.initialIndex,
  );
  late RecitationController _audio;
  late int _index = widget.initialIndex;
  Timer? _autoAdvance;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audio = context.read<RecitationController>();
  }

  @override
  void dispose() {
    _autoAdvance?.cancel();
    _pages.dispose();
    // Deferred: listeners must not be notified while the tree is locked.
    final audio = _audio;
    scheduleMicrotask(audio.stop);
    super.dispose();
  }

  RoutineKind? _routineOf(ContentCard card) =>
      widget.routine ??
      activeRoutineFor(card, context.read<DailyProgressController>().now);

  void _turn(int offset) {
    final target = _index + offset;
    if (target < 0 || target >= widget.cards.length) return;
    unawaited(
      _pages.animateToPage(
        target,
        duration: _turnDuration,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  void _onPageChanged(int index) {
    _autoAdvance?.cancel();
    unawaited(_audio.stop());
    setState(() => _index = index);
  }

  Future<void> _count(ContentCard card) async {
    unawaited(HapticFeedback.selectionClick());
    final completed = await context.read<DailyProgressController>().increment(
      card,
      _routineOf(card),
    );
    if (!completed || !mounted) return;

    unawaited(HapticFeedback.mediumImpact());
    if (widget.routine != null) {
      _autoAdvance = Timer(_autoAdvanceDelay, () => _turn(1));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>().settings;
    final progress = context.watch<DailyProgressController>();

    // The list can shrink under us, e.g. when un-saving in the Saved feed.
    final index = math.min(_index, widget.cards.length - 1);
    final current = widget.cards[index];
    final currentRoutine = _routineOf(current);
    final showCounter = widget.routine != null || current.isRepeated;

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pages,
            scrollDirection: Axis.vertical,
            onPageChanged: _onPageChanged,
            itemCount: widget.cards.length,
            itemBuilder: (context, position) {
              final card = widget.cards[position];
              return RemembranceCard(
                key: ValueKey(card.id),
                card: card,
                settings: settings,
                routine: _routineOf(card),
                position: position,
                total: widget.cards.length,
                onNext: () => _turn(1),
                onPrevious: () => _turn(-1),
              );
            },
          ),
        ),
        CardActionBar(
          card: current,
          counter: showCounter
              ? RepetitionRing(
                  count: progress.countOf(current, currentRoutine),
                  target: current.repeatCount,
                  onTap: () => _count(current),
                  onReset: () => progress.reset(current, currentRoutine),
                )
              : null,
        ),
      ],
    );
  }
}
