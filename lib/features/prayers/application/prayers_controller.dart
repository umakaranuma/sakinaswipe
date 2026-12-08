import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/utils/formats.dart';
import 'package:sakina_swipe/features/prayers/data/prayer_repository.dart';
import 'package:sakina_swipe/features/prayers/domain/prayer.dart';
import 'package:sakina_swipe/features/reminders/data/reminder_scheduler.dart';

/// The user's own prayer day: which times they keep, their reminders, and what
/// has been prayed today.
class PrayersController extends ChangeNotifier {
  PrayersController({
    required this._repository,
    required this._scheduler,
    this._clock = DateTime.now,
  }) : _prayers = _repository.load();

  static const maxCustomPrayers = 10;
  static const _firstCustomId = 200;

  final PrayerRepository _repository;
  final ReminderScheduler _scheduler;
  final DateTime Function() _clock;
  final List<Prayer> _prayers;

  String? _day;
  Set<int> _prayed = {};

  /// Every prayer, tracked or not, in order of the day.
  List<Prayer> get all =>
      [..._prayers]..sort((a, b) => a.minuteOfDay.compareTo(b.minuteOfDay));

  /// The prayers in the user's day.
  List<Prayer> get tracked => [
    for (final prayer in all)
      if (prayer.isTracked) prayer,
  ];

  int get prayedCount => tracked.where(isPrayed).length;

  /// The first tracked prayer still to come today and not yet prayed.
  Prayer? get next {
    final now = _clock();
    final minute = now.hour * 60 + now.minute;
    return tracked
        .where((prayer) => prayer.minuteOfDay >= minute && !isPrayed(prayer))
        .firstOrNull;
  }

  bool get canAdd =>
      _prayers.where((prayer) => prayer.isCustom).length < maxCustomPrayers;

  bool isPrayed(Prayer prayer) => _todayPrayed.contains(prayer.id);

  Future<void> togglePrayed(Prayer prayer) {
    final prayed = _todayPrayed;
    if (!prayed.remove(prayer.id)) prayed.add(prayer.id);
    notifyListeners();
    return _repository.savePrayed(_day!, prayed);
  }

  /// The ids ticked today.
  Set<int> get prayedIds => Set.unmodifiable(_todayPrayed);

  /// Takes over today's ticks from elsewhere.
  Future<void> restorePrayed(Set<int> ids) {
    final prayed = _todayPrayed
      ..clear()
      ..addAll(ids);
    notifyListeners();
    return _repository.savePrayed(_day!, prayed);
  }

  /// A new prayer of the user's own, not yet saved.
  Prayer draft() {
    final lastId = _prayers.fold(
      _firstCustomId - 1,
      (highest, prayer) => prayer.id > highest ? prayer.id : highest,
    );
    return Prayer(
      id: lastId + 1,
      name: '',
      type: PrayerType.custom,
      time: TimeOfDay.fromDateTime(_clock()),
    );
  }

  /// Adds or replaces [prayer] and brings its reminder up to date.
  ///
  /// Returns `false`, changing nothing, if it needs a notification permission
  /// the user declined.
  Future<bool> save(Prayer prayer) async {
    final notification = prayer.notification;
    if (notification.isEnabled && !await _scheduler.requestPermission()) {
      return false;
    }

    final index = _indexOf(prayer);
    if (index < 0) {
      _prayers.add(prayer);
    } else {
      _prayers[index] = prayer;
    }
    notifyListeners();
    await _repository.save(_prayers);
    await _scheduler.apply(notification);
    return true;
  }

  /// Deletes one of the user's own prayers. Presets can only be switched off.
  Future<void> remove(Prayer prayer) async {
    final index = _indexOf(prayer);
    if (index < 0 || !prayer.isCustom) return;

    // A later prayer may be given the same id.
    if (isPrayed(prayer)) await togglePrayed(prayer);
    _prayers.removeAt(index);
    notifyListeners();
    await _repository.save(_prayers);
    await _scheduler.apply(prayer.copyWith(isTracked: false).notification);
  }

  /// Takes over prayer times saved elsewhere and schedules their reminders.
  Future<void> restore(List<Prayer> prayers) async {
    final kept = {for (final prayer in prayers) prayer.id};
    final gone = [
      for (final prayer in _prayers)
        if (!kept.contains(prayer.id)) prayer,
    ];
    _prayers
      ..clear()
      ..addAll(prayers);
    notifyListeners();
    await _repository.save(_prayers);

    if (prayers.any((prayer) => prayer.notification.isEnabled)) {
      await _scheduler.requestPermission();
    }
    for (final prayer in gone) {
      await _scheduler.apply(prayer.copyWith(isTracked: false).notification);
    }
    for (final prayer in prayers) {
      await _scheduler.apply(prayer.notification);
    }
  }

  /// Re-registers enabled reminders, e.g. after the time zone changed.
  Future<void> reschedule() async {
    for (final prayer in _prayers) {
      final notification = prayer.notification;
      if (notification.isEnabled) await _scheduler.apply(notification);
    }
  }

  int _indexOf(Prayer prayer) =>
      _prayers.indexWhere((existing) => existing.id == prayer.id);

  Set<int> get _todayPrayed {
    final today = dayKey(_clock());
    if (today != _day) {
      _day = today;
      _prayed = _repository.loadPrayed(today);
    }
    return _prayed;
  }
}
