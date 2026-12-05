import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/chips.dart';
import 'package:sakina_swipe/core/widgets/disc_tile.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/credits/domain/source_credit.dart';

/// One credited work: who it is from and under which terms, the full wording
/// on request, and its links.
class SourceCard extends StatelessWidget {
  const SourceCard({required this.credit, required this.onOpen, super.key});

  final SourceCredit credit;
  final ValueChanged<SourceLink> onOpen;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: EdgeInsets.zero,
      borderRadius: AppRadius.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: const EdgeInsets.all(AppSpacing.md), child: _about),
          const Divider(),
          _fullCredit,
          for (final link in credit.links) ...[const Divider(), _linkRow(link)],
        ],
      ),
    );
  }

  Widget get _about => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.sm,
    children: [
      Row(
        spacing: AppSpacing.sm,
        children: [
          TintedDisc(child: Icon(_icon)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(credit.title, style: AppTypography.titleSm),
                Text(credit.provider, style: AppTypography.bodySm),
              ],
            ),
          ),
        ],
      ),
      Text(credit.summary, style: AppTypography.bodyMd),
      TagLabel(label: credit.licence),
    ],
  );

  Widget get _fullCredit => ExpansionTile(
    title: const Text('Full credit', style: AppTypography.labelLg),
    shape: const Border(),
    collapsedShape: const Border(),
    iconColor: AppColors.primary,
    expandedCrossAxisAlignment: CrossAxisAlignment.start,
    childrenPadding: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      0,
      AppSpacing.md,
      AppSpacing.md,
    ),
    children: [SelectableText(credit.notice, style: AppTypography.bodyMd)],
  );

  Widget _linkRow(SourceLink link) => ListTile(
    dense: true,
    title: Text(
      link.label,
      style: AppTypography.labelLg.copyWith(color: AppColors.primary),
    ),
    subtitle: Text(link.address, style: AppTypography.bodySm),
    trailing: const Icon(Icons.open_in_new, size: 18, color: AppColors.primary),
    onTap: () => onOpen(link),
  );

  IconData get _icon => switch (credit.subject) {
    CreditSubject.arabicText => Icons.menu_book_outlined,
    CreditSubject.translation => Icons.translate,
    CreditSubject.duas => Icons.auto_stories_outlined,
    CreditSubject.recitation => Icons.headphones_outlined,
  };
}
