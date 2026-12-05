import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/widgets/disc_tile.dart';

/// A tappable row of a numbered index, such as a surah or a chapter.
class NumberedTile extends StatelessWidget {
  const NumberedTile({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
    super.key,
  });

  final int number;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return DiscTile(
      leading: TintedDisc.text('$number'),
      title: title,
      subtitle: subtitle,
      onTap: onTap,
      trailing: trailing,
    );
  }
}
