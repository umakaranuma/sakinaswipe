import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';

/// One licence text on a white sheet. A sliver that builds its paragraphs as
/// they scroll into view, because some texts are very long.
class LicenceSheet extends StatelessWidget {
  const LicenceSheet({required this.licence, this.heading, super.key});

  final LicenseEntry licence;
  final String? heading;

  @override
  Widget build(BuildContext context) {
    final lines = <Widget>[
      if (heading case final heading?)
        Text(heading, style: AppTypography.labelLg),
      for (final paragraph in licence.paragraphs) _paragraph(paragraph),
    ];

    return DecoratedSliver(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadius.lg,
        border: Border.all(color: AppColors.outlineVariant),
      ),
      sliver: SliverPadding(
        padding: const EdgeInsets.all(AppSpacing.md),
        sliver: SliverList.separated(
          itemCount: lines.length,
          itemBuilder: (_, position) => lines[position],
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        ),
      ),
    );
  }

  static Widget _paragraph(LicenseParagraph paragraph) {
    if (paragraph.indent == LicenseParagraph.centeredIndent) {
      return Text(
        paragraph.text,
        textAlign: TextAlign.center,
        style: AppTypography.labelLg,
      );
    }
    return Padding(
      padding: EdgeInsets.only(left: AppSpacing.md * paragraph.indent),
      child: Text(paragraph.text, style: AppTypography.bodyMd),
    );
  }
}
