import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/config/app_config.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/audio/domain/recitation_credit.dart';
import 'package:sakina_swipe/features/audio/presentation/downloads_screen.dart';
import 'package:sakina_swipe/features/auth/presentation/widgets/account_section.dart';
import 'package:sakina_swipe/features/credits/presentation/licences_screen.dart';
import 'package:sakina_swipe/features/credits/presentation/open_link.dart';
import 'package:sakina_swipe/features/credits/presentation/sources_screen.dart';
import 'package:sakina_swipe/features/prayers/presentation/manage_prayers_screen.dart';
import 'package:sakina_swipe/features/reminders/domain/reminder.dart';
import 'package:sakina_swipe/features/reminders/presentation/reminder_tile.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/focus_picker.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/pro_section.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/reading_preferences.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/settings_group.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/text_size_control.dart';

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
            SettingsGroup(
              children: [
                SettingsRow(
                  icon: Icons.mosque_outlined,
                  title: 'My prayer times',
                  onTap: () =>
                      Navigator.of(context).push(ManagePrayersScreen.route()),
                ),
              ],
            ),
            const SectionHeader(title: 'Daily reminders'),
            for (final slot in ReminderSlot.values)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: ReminderTile(slot: slot),
              ),
            const SectionHeader(title: 'Account'),
            const AccountSection(),
            const SectionHeader(title: 'Sakina Pro'),
            const ProSection(),
            const SectionHeader(title: 'Storage & about'),
            SettingsGroup(
              children: [
                SettingsRow(
                  icon: Icons.download_for_offline_outlined,
                  title: 'Downloaded audio',
                  onTap: () =>
                      Navigator.of(context).push(DownloadsScreen.route()),
                ),
                SettingsRow(
                  icon: Icons.menu_book_outlined,
                  title: 'Sources & credits',
                  onTap: () =>
                      Navigator.of(context).push(SourcesScreen.route()),
                ),
                SettingsRow(
                  icon: Icons.info_outline,
                  title: 'Licences',
                  onTap: () =>
                      Navigator.of(context).push(LicencesScreen.route()),
                ),
                SettingsRow(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy policy',
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () =>
                      unawaited(openLink(context, AppConfig.privacyPolicyUrl)),
                ),
                SettingsRow(
                  icon: Icons.description_outlined,
                  title: 'Terms of use',
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => unawaited(openLink(context, AppConfig.termsUrl)),
                ),
              ],
            ),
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
}
