import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_shadows.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/core/widgets/brand_mark.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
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

  ReadingTheme get _theme => settings.readingTheme;

  TextStyle get _mutedStyle =>
      AppTypography.bodySm.copyWith(color: _theme.mutedText);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xxs,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: _theme.gradient,
          borderRadius: AppRadius.xl,
          border: Border.all(color: _theme.border),
          boxShadow: AppShadows.page,
        ),
        child: ClipRRect(
          borderRadius: AppRadius.xl,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: -28,
                right: -36,
                child: BrandWatermark(size: 168, color: _theme.accent),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header,
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      card.title,
                      textAlign: TextAlign.center,
                      style: AppTypography.titleSm.copyWith(color: _theme.text),
                    ),
                    Expanded(child: _text),
                    _footer,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget get _header => Row(
    spacing: AppSpacing.xs,
    children: [
      Expanded(
        child: Align(
          alignment: Alignment.centerLeft,
          child: TagLabel(
            label: card.categoryLabel(routine),
            background: _theme.tagBackground,
            foreground: _theme.text,
            dotColor: _theme.accent,
          ),
        ),
      ),
      Text('${position + 1} / $total', style: _mutedStyle),
    ],
  );

  /// Centred when short, scrollable when long. The edges fade, so text that
  /// runs on is not cut off abruptly.
  Widget get _text => LayoutBuilder(
    builder: (context, constraints) {
      final fade = (AppSpacing.lg / constraints.maxHeight).clamp(0.0, 0.5);

      return ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Color(0x00000000),
            Color(0xFF000000),
            Color(0xFF000000),
            Color(0x00000000),
          ],
          stops: [0, fade, 1 - fade, 1],
        ).createShader(bounds),
        child: OverscrollPageHandoff(
          onNext: onNext,
          onPrevious: onPrevious,
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: RemembranceText(
                    card: card,
                    settings: settings,
                    theme: _theme,
                    translationAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget get _footer => Column(
    spacing: AppSpacing.xs,
    children: [
      Divider(color: _theme.border),
      Row(
        spacing: AppSpacing.xs,
        children: [
          Icon(Icons.menu_book_outlined, size: 16, color: _theme.accent),
          Expanded(child: Text(card.reference, style: _mutedStyle)),
          if (_hasNext)
            Row(
              children: [
                Text('Swipe up', style: _mutedStyle),
                Icon(
                  Icons.keyboard_arrow_up,
                  size: 16,
                  color: _theme.mutedText,
                ),
              ],
            ),
        ],
      ),
    ],
  );
}
