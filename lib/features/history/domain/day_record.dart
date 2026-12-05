import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';

/// What was done on one day.
@immutable
class DayRecord {
  const DayRecord({
    this.prayersPrayed = 0,
    this.prayersTracked = 0,
    this.recitations = 0,
    this.routines = const {},
  });

  factory DayRecord.fromJson(Map<String, Object?> json) => DayRecord(
    prayersPrayed: json['prayed'] as int? ?? 0,
    prayersTracked: json['tracked'] as int? ?? 0,
    recitations: json['recitations'] as int? ?? 0,
    routines: {
      for (final name in json['routines'] as List<Object?>? ?? const [])
        ?RoutineKind.values.asNameMap()[name],
    },
  );

  final int prayersPrayed;

  /// How many prayers the user's day held.
  final int prayersTracked;
  final int recitations;

  /// Adhkar sets that were finished.
  final Set<RoutineKind> routines;

  /// Whether the day counts towards a streak.
  bool get isActive => prayersPrayed > 0 || recitations > 0;

  /// Every prayer of the day was prayed.
  bool get isFullPrayerDay =>
      prayersTracked > 0 && prayersPrayed >= prayersTracked;

  Map<String, Object?> toJson() => {
    'prayed': prayersPrayed,
    'tracked': prayersTracked,
    'recitations': recitations,
    'routines': [for (final routine in routines) routine.name],
  };

  @override
  bool operator ==(Object other) =>
      other is DayRecord &&
      other.prayersPrayed == prayersPrayed &&
      other.prayersTracked == prayersTracked &&
      other.recitations == recitations &&
      setEquals(other.routines, routines);

  @override
  int get hashCode => Object.hash(
    prayersPrayed,
    prayersTracked,
    recitations,
    Object.hashAllUnordered(routines),
  );
}
