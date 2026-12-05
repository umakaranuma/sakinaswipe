import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/prayers/application/prayers_controller.dart';
import 'package:sakina_swipe/features/prayers/domain/prayer.dart';
import 'package:sakina_swipe/features/prayers/presentation/widgets/prayer_editor_sheet.dart';

/// Opens the editor for [prayer] and applies what the user decides.
Future<void> editPrayer(
  BuildContext context,
  Prayer prayer, {
  bool isNew = false,
}) async {
  final edit = await showModalBottomSheet<PrayerEdit>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => PrayerEditorSheet(prayer: prayer, isNew: isNew),
  );
  if (edit == null || !context.mounted) return;

  switch (edit) {
    case PrayerSaved(prayer: final changed):
      await savePrayer(context, changed);
    case PrayerDeleted():
      await context.read<PrayersController>().remove(prayer);
  }
}

/// Saves [prayer] and tells the user if its reminder is not allowed.
Future<void> savePrayer(BuildContext context, Prayer prayer) async {
  final saved = await context.read<PrayersController>().save(prayer);
  if (saved || !context.mounted) return;
  showMessage(context, 'Allow notifications to turn on reminders.');
}
