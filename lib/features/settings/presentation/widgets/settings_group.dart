import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/disc_tile.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';

/// One row of a settings group: an icon, what it is, and what it holds now.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing = const Icon(Icons.chevron_right),
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      leading: TintedDisc(child: Icon(icon)),
      title: Text(title, style: AppTypography.titleSm),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: AppTypography.bodySm),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

/// Related rows on one card, separated by hairlines.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({required this.children, super.key});

  final List<Widget> children;

  /// Where a row's text starts, so the hairlines line up under it.
  static const _textIndent = 68.0;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: EdgeInsets.zero,
      borderRadius: AppRadius.lg,
      child: Column(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) const Divider(indent: _textIndent),
            child,
          ],
        ],
      ),
    );
  }
}

/// A titled part of the settings screen.
class SettingsSection extends StatelessWidget {
  const SettingsSection({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.xxs,
              bottom: AppSpacing.xs,
            ),
            child: Text(
              title.toUpperCase(),
              style: AppTypography.labelSm.copyWith(letterSpacing: 1.2),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
