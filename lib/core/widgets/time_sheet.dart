import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/app_sheet.dart';

/// Asks for a time of day on scrolling wheels. `null` when dismissed.
Future<TimeOfDay?> pickTime(
  BuildContext context, {
  required TimeOfDay initial,
}) => showAppSheet<TimeOfDay>(context, builder: (_) => _TimeSheet(initial));

class _TimeSheet extends StatefulWidget {
  const _TimeSheet(this.initial);

  final TimeOfDay initial;

  @override
  State<_TimeSheet> createState() => _TimeSheetState();
}

class _TimeSheetState extends State<_TimeSheet> {
  late TimeOfDay _time = widget.initial;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetHeader(title: 'Choose a time'),
        SizedBox(
          height: 200,
          child: CupertinoTheme(
            data: CupertinoThemeData(
              textTheme: CupertinoTextThemeData(
                // The app's own typeface, like everything around the wheels.
                dateTimePickerTextStyle: AppTypography.headlineMd.copyWith(
                  fontSize: 21,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.time,
              use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
              // Only the time is read; the date is a placeholder.
              initialDateTime: DateTime(
                2000,
                1,
                1,
                widget.initial.hour,
                widget.initial.minute,
              ),
              onDateTimeChanged: (value) =>
                  _time = TimeOfDay.fromDateTime(value),
            ),
          ),
        ),
        PrimaryButton(
          label: 'Set time',
          onPressed: () => Navigator.of(context).pop(_time),
        ),
      ],
    );
  }
}
