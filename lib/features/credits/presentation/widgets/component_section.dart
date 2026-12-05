import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/widgets/disc_tile.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/credits/domain/bundled_font.dart';
import 'package:sakina_swipe/features/credits/domain/licence_catalog.dart';
import 'package:sakina_swipe/features/credits/presentation/licence_text_screen.dart';

/// A heading and one tile per component, or nothing when there are none.
List<Widget> componentSection(
  BuildContext context, {
  required String title,
  required List<LicensedComponent> components,
}) {
  if (components.isEmpty) return const [];

  return [
    SectionHeader(title: title, trailing: '${components.length}'),
    for (final component in components) _ComponentTile(component),
  ];
}

class _ComponentTile extends StatelessWidget {
  const _ComponentTile(this.component);

  final LicensedComponent component;

  @override
  Widget build(BuildContext context) {
    final font = bundledFonts
        .where((font) => font.name == component.name)
        .firstOrNull;

    return DiscTile(
      leading: font == null
          ? TintedDisc.text(component.name.characters.first.toUpperCase())
          : const TintedDisc(
              background: AppColors.secondaryContainer,
              child: Icon(Icons.text_fields),
            ),
      title: component.name,
      subtitle: font == null
          ? component.licenceCount
          : '${font.use} · SIL Open Font License',
      trailing: const Icon(Icons.chevron_right),
      onTap: () =>
          Navigator.of(context).push(LicenceTextScreen.route(component)),
    );
  }
}
