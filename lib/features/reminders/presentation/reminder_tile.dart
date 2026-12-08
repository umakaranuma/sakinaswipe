import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/disc_tile.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/core/widgets/time_sheet.dart';
import 'package:sakina_swipe/features/reminders/application/reminders_controller.dart';
import 'package:sakina_swipe/features/reminders/domain/reminder.dart';

/// One daily reminder: tap to change its time, switch it on or off.
class ReminderTile extends StatelessWidget {
  const ReminderTile({required this.slot, super.key});

  final ReminderSlot slot;

  @override
  Widget build(BuildContext context) {
    final reminder = context.select<RemindersController, Reminder>(
      (controller) => controller.reminderFor(slot),
    );

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      leading: TintedDisc(child: Icon(slot.icon)),
      title: Text(slot.title, style: AppTypography.titleSm),
      subtitle: Text(
        '${reminder.time.format(context)} · Tap to change',
        style: AppTypography.bodySm,
      ),
      trailing: Switch(
        value: reminder.isEnabled,
        onChanged: (enabled) =>
            _update(context, reminder.copyWith(isEnabled: enabled)),
      ),
      onTap: () => unawaited(_pickTime(context, reminder)),
    );
  }

  Future<void> _pickTime(BuildContext context, Reminder reminder) async {
    final time = await pickTime(context, initial: reminder.time);
    if (time == null || !context.mounted) return;
    await _update(context, reminder.copyWith(time: time, isEnabled: true));
  }

  Future<void> _update(BuildContext context, Reminder reminder) async {
    final applied = await context.read<RemindersController>().update(reminder);
    if (applied || !context.mounted) return;
    showMessage(context, 'Allow notifications to turn on reminders.');
  }
}
