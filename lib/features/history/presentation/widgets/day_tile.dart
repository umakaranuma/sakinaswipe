import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/history/domain/activity_summary.dart';

/// What was done on one recent day.
class DayTile extends StatelessWidget {
  const DayTile({required this.day, required this.today, super.key});

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final CalendarDay day;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final record = day.record!;
    final parts = [
      '${record.prayersPrayed} of ${record.prayersTracked} prayed',
      if (record.recitations > 0) '${record.recitations} recitations',
      for (final routine in record.routines) routine.title,
    ];

    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_label, style: AppTypography.titleSm),
            Text(parts.join(' · '), style: AppTypography.bodySm),
          ],
        ),
      ),
    );
  }

  String get _label {
    final date = day.date;
    return switch (today.difference(date).inDays) {
      0 => 'Today',
      1 => 'Yesterday',
      _ =>
        '${_weekdays[date.weekday - 1]} ${date.day} ${_months[date.month - 1]}',
    };
  }
}
