import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/features/prayers/domain/prayer.dart';

/// What the user decided in the editor.
sealed class PrayerEdit {
  const PrayerEdit();
}

class PrayerSaved extends PrayerEdit {
  const PrayerSaved(this.prayer);

  final Prayer prayer;
}

class PrayerDeleted extends PrayerEdit {
  const PrayerDeleted();
}

/// Form for one prayer. Pops with a [PrayerEdit], or nothing if dismissed.
class PrayerEditorSheet extends StatefulWidget {
  const PrayerEditorSheet({
    required this.prayer,
    required this.isNew,
    super.key,
  });

  final Prayer prayer;
  final bool isNew;

  @override
  State<PrayerEditorSheet> createState() => _PrayerEditorSheetState();
}

class _PrayerEditorSheetState extends State<PrayerEditorSheet> {
  static const _maxNameLength = 24;

  late Prayer _prayer = widget.prayer;
  late final _name = TextEditingController(text: widget.prayer.name);

  bool get _isValid => _prayer.name.trim().isNotEmpty;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _change(Prayer prayer) => setState(() => _prayer = prayer);

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _prayer.time,
    );
    if (time == null || !mounted) return;
    _change(_prayer.copyWith(time: time));
  }

  void _save() => Navigator.of(
    context,
  ).pop(PrayerSaved(_prayer.copyWith(name: _prayer.name.trim())));

  void _delete() => Navigator.of(context).pop(const PrayerDeleted());

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [
              Text(
                widget.isNew ? 'Add a prayer time' : widget.prayer.name,
                style: AppTypography.titleMd,
              ),
              if (_prayer.isCustom)
                TextField(
                  controller: _name,
                  autofocus: widget.isNew,
                  maxLength: _maxNameLength,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    hintText: "e.g. Ishraq, Jumu'ah",
                  ),
                  onChanged: (name) => _change(_prayer.copyWith(name: name)),
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Time'),
                trailing: Text(
                  _prayer.time.format(context),
                  style: AppTypography.titleSm,
                ),
                onTap: _pickTime,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Show in my day'),
                value: _prayer.isTracked,
                onChanged: (value) =>
                    _change(_prayer.copyWith(isTracked: value)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Remind me'),
                value: _prayer.isTracked && _prayer.isReminderOn,
                onChanged: _prayer.isTracked
                    ? (value) => _change(_prayer.copyWith(isReminderOn: value))
                    : null,
              ),
              PrimaryButton(label: 'Save', onPressed: _isValid ? _save : null),
              if (_prayer.isCustom && !widget.isNew)
                TextButton(
                  onPressed: _delete,
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  child: const Text('Delete this prayer'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
