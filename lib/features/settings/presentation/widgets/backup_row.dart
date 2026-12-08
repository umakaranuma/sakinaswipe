import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/settings_group.dart';
import 'package:sakina_swipe/features/sync/application/sync_controller.dart';

/// Whether the account has the latest of this device. Tapping backs up now.
class BackupRow extends StatelessWidget {
  const BackupRow({super.key});

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncController>();
    final (icon, subtitle) = switch (sync.status) {
      SyncStatus.syncing => (Icons.cloud_sync_outlined, 'Backing up…'),
      SyncStatus.failed => (
        Icons.cloud_off_outlined,
        'Could not back up. Tap to try again',
      ),
      SyncStatus.idle => (
        Icons.cloud_done_outlined,
        _lastBackup(context, sync.lastSyncedAt),
      ),
    };

    return SettingsRow(
      icon: icon,
      title: 'Backup',
      subtitle: subtitle,
      trailing: const Icon(Icons.refresh),
      onTap: () => unawaited(sync.syncNow()),
    );
  }

  static String _lastBackup(BuildContext context, DateTime? at) {
    if (at == null) return 'Not backed up yet';

    final day = DateUtils.isSameDay(at, DateTime.now())
        ? 'today'
        : 'on ${MaterialLocalizations.of(context).formatShortDate(at)}';
    return 'Backed up $day at ${TimeOfDay.fromDateTime(at).format(context)}';
  }
}
