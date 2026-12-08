import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/config/app_config.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/features/audio/domain/recitation_credit.dart';
import 'package:sakina_swipe/features/audio/presentation/downloads_screen.dart';
import 'package:sakina_swipe/features/credits/presentation/licences_screen.dart';
import 'package:sakina_swipe/features/credits/presentation/open_link.dart';
import 'package:sakina_swipe/features/credits/presentation/sources_screen.dart';
import 'package:sakina_swipe/features/prayers/presentation/manage_prayers_screen.dart';
import 'package:sakina_swipe/features/reminders/domain/reminder.dart';
import 'package:sakina_swipe/features/reminders/presentation/reminder_tile.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/account_card.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/focus_sheet.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/pro_section.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/reading_sheet.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/settings_group.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/sign_out_button.dart';

/// From the person, to what they paid for, to daily use, to the small print,
/// and signing out last.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const SettingsScreen());

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>().settings;

    void open(Route<void> route) =>
        unawaited(Navigator.of(context).push(route));

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            const AccountCard(),
            const SettingsSection(title: 'Sakina Pro', child: ProSection()),
            SettingsSection(
              title: 'Daily practice',
              child: SettingsGroup(
                children: [
                  SettingsRow(
                    icon: Icons.mosque_outlined,
                    title: 'My prayer times',
                    onTap: () => open(ManagePrayersScreen.route()),
                  ),
                  for (final slot in ReminderSlot.values)
                    ReminderTile(slot: slot),
                ],
              ),
            ),
            SettingsSection(
              title: 'Reading',
              child: SettingsGroup(
                children: [
                  SettingsRow(
                    icon: Icons.text_fields,
                    title: 'Text & themes',
                    subtitle:
                        '${settings.readingTheme.label} · '
                        '${(settings.textScale * 100).round()}% text size',
                    onTap: () => unawaited(showReadingSheet(context)),
                  ),
                  SettingsRow(
                    icon: Icons.track_changes_outlined,
                    title: 'Your focus',
                    subtitle: settings.intent?.title ?? 'Not chosen yet',
                    onTap: () => unawaited(showFocusSheet(context)),
                  ),
                  SettingsRow(
                    icon: Icons.download_for_offline_outlined,
                    title: 'Downloaded audio',
                    onTap: () => open(DownloadsScreen.route()),
                  ),
                ],
              ),
            ),
            SettingsSection(
              title: 'About',
              child: SettingsGroup(
                children: [
                  SettingsRow(
                    icon: Icons.menu_book_outlined,
                    title: 'Sources & credits',
                    onTap: () => open(SourcesScreen.route()),
                  ),
                  SettingsRow(
                    icon: Icons.info_outline,
                    title: 'Licences',
                    onTap: () => open(LicencesScreen.route()),
                  ),
                  SettingsRow(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy policy',
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => unawaited(
                      openLink(context, AppConfig.privacyPolicyUrl),
                    ),
                  ),
                  SettingsRow(
                    icon: Icons.description_outlined,
                    title: 'Terms of use',
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () =>
                        unawaited(openLink(context, AppConfig.termsUrl)),
                  ),
                ],
              ),
            ),
            const SignOutButton(),
            const SizedBox(height: AppSpacing.lg),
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
