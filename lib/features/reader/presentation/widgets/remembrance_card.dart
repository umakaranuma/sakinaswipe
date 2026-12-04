import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';
import 'package:sakina_swipe/features/reader/presentation/widgets/overscroll_page_handoff.dart';
import 'package:sakina_swipe/features/reader/presentation/widgets/remembrance_text.dart';
import 'package:sakina_swipe/features/settings/domain/app_settings.dart';

/// One full page of the swipe deck.
class RemembranceCard extends StatelessWidget {
  const RemembranceCard({
    required this.card,
    required this.settings,
    required this.routine,
    required this.position,
    required this.total,
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  final ContentCard card;
  final AppSettings settings;
  final RoutineKind? routine;

  /// Zero-based index of this card in a deck of [total] cards.
  final int position;
  final int total;

  final VoidCallback onNext;
  final VoidCallback onPrevious;

  bool get _hasNext => position < total - 1;

  @override
  Widget build(BuildContext context) {
    final theme = settings.readingTheme;
    final footerStyle = AppTypography.bodySm.copyWith(color: theme.mutedText);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: SurfaceCard(
          color: theme.background,
          borderColor: theme.border,
          borderRadius: AppRadius.lg,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TagLabel(
                        label: card.categoryLabel(routine),
                        background: theme.tagBackground,
                        foreground: theme.text,
                        dotColor: theme.accent,
                      ),
                    ),
                  ),
                  Text('${position + 1} / $total', style: footerStyle),
                ],
              ),
              Flexible(
                child: OverscrollPageHandoff(
                  onNext: onNext,
                  onPrevious: onPrevious,
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xl,
                    ),
                    child: RemembranceText(
                      card: card,
                      settings: settings,
                      theme: theme,
                    ),
                  ),
                ),
              ),
              Divider(color: theme.border),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(child: Text(card.reference, style: footerStyle)),
                  if (_hasNext) ...[
                    Text('Swipe up', style: footerStyle),
                    Icon(
                      Icons.keyboard_arrow_up,
                      size: 16,
                      color: theme.mutedText,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
