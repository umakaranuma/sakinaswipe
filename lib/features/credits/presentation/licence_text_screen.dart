import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/features/credits/domain/licence_catalog.dart';
import 'package:sakina_swipe/features/credits/presentation/widgets/licence_sheet.dart';

/// The full licence texts of one component.
class LicenceTextScreen extends StatelessWidget {
  const LicenceTextScreen({required this.component, super.key});

  final LicensedComponent component;

  static Route<void> route(LicensedComponent component) => MaterialPageRoute(
    builder: (_) => LicenceTextScreen(component: component),
  );

  @override
  Widget build(BuildContext context) {
    final licences = component.licences;

    return Scaffold(
      appBar: AppBar(title: Text(component.name)),
      body: SafeArea(
        child: SelectionArea(
          child: CustomScrollView(
            slivers: [
              for (final (index, LicenseEntry licence) in licences.indexed)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.xs,
                  ),
                  sliver: LicenceSheet(
                    licence: licence,
                    heading: licences.length == 1
                        ? null
                        : 'Licence ${index + 1} of ${licences.length}',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
