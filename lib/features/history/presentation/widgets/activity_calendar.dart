import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/history/domain/activity_summary.dart';
import 'package:sakina_swipe/features/history/domain/day_record.dart';

/// A grid of weeks, each day shaded by how much was done.
class ActivityCalendar extends StatelessWidget {
  const ActivityCalendar({required this.days, super.key});

  /// Consecutive days, starting on a Monday.
  final List<CalendarDay> days;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        spacing: AppSpacing.xs,
        children: [
          _week([
            for (final name in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
              Text(name, style: AppTypography.labelSm),
          ]),
          for (var start = 0; start < days.length; start += 7)
            _week([for (final day in days.skip(start).take(7)) _cell(day)]),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.md,
            children: [
              _Key(color: _some, label: 'Some'),
              _Key(color: _full, label: 'All prayers'),
            ],
          ),
        ],
      ),
    );
  }

  static const _none = AppColors.surfaceContainerLow;
  static const _some = Color(0xFFA9CDB4);
  static const _full = AppColors.primary;

  static Color _shade(DayRecord? record) {
    if (record == null || !record.isActive) return _none;
    return record.isFullPrayerDay ? _full : _some;
  }

  /// Seven equal columns; a short last week is padded.
  static Widget _week(List<Widget> cells) => Row(
    children: [
      for (var column = 0; column < 7; column++)
        Expanded(
          child: Center(child: column < cells.length ? cells[column] : null),
        ),
    ],
  );

  Widget _cell(CalendarDay day) {
    final color = _shade(day.record);

    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, borderRadius: AppRadius.sm),
      child: Text(
        '${day.date.day}',
        style: AppTypography.labelSm.copyWith(
          color: color == _full ? AppColors.onPrimary : AppColors.onSurface,
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xxs,
      children: [
        Icon(Icons.square_rounded, size: 14, color: color),
        Text(label, style: AppTypography.bodySm),
      ],
    );
  }
}
