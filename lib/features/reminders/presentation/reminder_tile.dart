import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/reminders/application/reminders_controller.dart';
import 'package:sakina_swipe/features/reminders/domain/reminder.dart';

/// Switch and time picker for one daily reminder.
class ReminderTile extends StatelessWidget {
  const ReminderTile({required this.slot, super.key});

  final ReminderSlot slot;

  @override
  Widget build(BuildContext context) {
    final reminder = context.select<RemindersController, Reminder>(
      (controller) => controller.reminderFor(slot),
    );

    return SurfaceCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          Icon(slot.icon, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(slot.title, style: AppTypography.titleSm),
                TextButton(
                  onPressed: () => _pickTime(context, reminder),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                  ),
                  child: Text('${reminder.time.format(context)} · Change'),
                ),
              ],
            ),
          ),
          Switch(
            value: reminder.isEnabled,
            onChanged: (enabled) =>
                _update(context, reminder.copyWith(isEnabled: enabled)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickTime(BuildContext context, Reminder reminder) async {
    final time = await showTimePicker(
      context: context,
      initialTime: reminder.time,
    );
    if (time == null || !context.mounted) return;
    await _update(context, reminder.copyWith(time: time, isEnabled: true));
  }

  Future<void> _update(BuildContext context, Reminder reminder) async {
    final applied = await context.read<RemindersController>().update(reminder);
    if (applied || !context.mounted) return;
    showMessage(context, 'Allow notifications to turn on reminders.');
  }
}
