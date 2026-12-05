import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/prayers/application/prayers_controller.dart';
import 'package:sakina_swipe/features/prayers/domain/prayer.dart';
import 'package:sakina_swipe/features/prayers/presentation/prayer_actions.dart';

/// Chooses which prayers make up the user's day, and when.
class ManagePrayersScreen extends StatelessWidget {
  const ManagePrayersScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const ManagePrayersScreen());

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PrayersController>();
    final prayers = controller.all;

    return Scaffold(
      appBar: AppBar(title: const Text('My prayer times')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            const Text(
              'Switch on the prayers you keep and set each to your local '
              'timetable. Times are not calculated automatically.',
              style: AppTypography.bodyMd,
            ),
            for (final type in PrayerType.values)
              ..._section(context, type, [
                for (final prayer in prayers)
                  if (prayer.type == type) prayer,
              ]),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: 'Add your own',
              onPressed: controller.canAdd
                  ? () => editPrayer(context, controller.draft(), isNew: true)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _section(
    BuildContext context,
    PrayerType type,
    List<Prayer> prayers,
  ) {
    if (prayers.isEmpty) return const [];
    return [
      SectionHeader(title: type.label),
      SurfaceCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final prayer in prayers)
              ListTile(
                key: ValueKey(prayer.id),
                title: Text(prayer.name, style: AppTypography.titleSm),
                subtitle: Text(prayer.time.format(context)),
                trailing: Switch(
                  value: prayer.isTracked,
                  onChanged: (tracked) =>
                      savePrayer(context, prayer.copyWith(isTracked: tracked)),
                ),
                onTap: () => editPrayer(context, prayer),
              ),
          ],
        ),
      ),
    ];
  }
}
