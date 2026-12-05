import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/config/app_config.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/audio/domain/recitation_credit.dart';
import 'package:sakina_swipe/features/audio/presentation/downloads_screen.dart';
import 'package:sakina_swipe/features/credits/presentation/licences_screen.dart';
import 'package:sakina_swipe/features/credits/presentation/sources_screen.dart';
import 'package:sakina_swipe/features/prayers/presentation/manage_prayers_screen.dart';
import 'package:sakina_swipe/features/reminders/domain/reminder.dart';
import 'package:sakina_swipe/features/reminders/presentation/reminder_tile.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/focus_picker.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/reading_preferences.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/text_size_control.dart';
import 'package:sakina_swipe/features/subscription/data/subscription_service.dart';
import 'package:sakina_swipe/features/subscription/presentation/paywall_screen.dart';
import 'package:sakina_swipe/features/subscription/presentation/purchase_feedback.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const SettingsScreen());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            const SectionHeader(title: 'Your focus'),
            const FocusPicker(),
            const SectionHeader(title: 'Reading'),
            const TextSizeControl(),
            const SizedBox(height: AppSpacing.sm),
            const ReadingPreferences(),
            const SectionHeader(title: 'Prayers'),
            _group([
              _row(
                icon: Icons.mosque_outlined,
                title: 'My prayer times',
                onTap: () =>
                    Navigator.of(context).push(ManagePrayersScreen.route()),
              ),
            ]),
            const SectionHeader(title: 'Daily reminders'),
            for (final slot in ReminderSlot.values)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: ReminderTile(slot: slot),
              ),
            const SectionHeader(title: 'Sakina Pro'),
            _group([
              _row(
                icon: Icons.workspace_premium_outlined,
                title: 'View plans',
                onTap: () => Navigator.of(context).push(PaywallScreen.route()),
              ),
              _row(
                icon: Icons.restore,
                title: 'Restore purchases',
                onTap: () => _restore(context),
              ),
            ]),
            const SectionHeader(title: 'Storage & about'),
            _group([
              _row(
                icon: Icons.download_for_offline_outlined,
                title: 'Downloaded audio',
                onTap: () =>
                    Navigator.of(context).push(DownloadsScreen.route()),
              ),
              _row(
                icon: Icons.menu_book_outlined,
                title: 'Sources & credits',
                onTap: () => Navigator.of(context).push(SourcesScreen.route()),
              ),
              _row(
                icon: Icons.info_outline,
                title: 'Licences',
                onTap: () => Navigator.of(context).push(LicencesScreen.route()),
              ),
            ]),
            const SizedBox(height: AppSpacing.md),
            const Text(
              '${AppConfig.appName}\n${RecitationCredit.line}',
              textAlign: TextAlign.center,
              style: AppTypography.bodySm,
            ),
          ],
        ),
      ),
    );
  }

  static Widget _group(List<Widget> rows) => SurfaceCard(
    padding: EdgeInsets.zero,
    child: Column(children: rows),
  );

  static Widget _row({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Future<void> _restore(BuildContext context) async {
    final outcome = await context.read<SubscriptionService>().restore();
    if (!context.mounted) return;
    if (outcome.message case final message?) showMessage(context, message);
  }
}
