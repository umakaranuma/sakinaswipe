import 'package:flutter/material.dart';
import 'package:sakina_swipe/features/prayers/domain/prayer.dart';

/// The prayers offered out of the box. The five obligatory ones start in the
/// user's day; voluntary ones are there to switch on.
///
/// The times are only starting points: they vary with place and season, so the
/// user sets them to their local timetable.
const presetPrayers = [
  Prayer(
    id: 100,
    name: 'Fajr',
    type: PrayerType.obligatory,
    time: TimeOfDay(hour: 5, minute: 0),
  ),
  Prayer(
    id: 101,
    name: 'Dhuhr',
    type: PrayerType.obligatory,
    time: TimeOfDay(hour: 12, minute: 30),
  ),
  Prayer(
    id: 102,
    name: 'Asr',
    type: PrayerType.obligatory,
    time: TimeOfDay(hour: 15, minute: 45),
  ),
  Prayer(
    id: 103,
    name: 'Maghrib',
    type: PrayerType.obligatory,
    time: TimeOfDay(hour: 18, minute: 15),
  ),
  Prayer(
    id: 104,
    name: 'Isha',
    type: PrayerType.obligatory,
    time: TimeOfDay(hour: 19, minute: 45),
  ),
  Prayer(
    id: 105,
    name: 'Tahajjud',
    type: PrayerType.voluntary,
    time: TimeOfDay(hour: 3, minute: 30),
    isTracked: false,
  ),
  Prayer(
    id: 106,
    name: 'Duha',
    type: PrayerType.voluntary,
    time: TimeOfDay(hour: 8, minute: 30),
    isTracked: false,
  ),
  Prayer(
    id: 107,
    name: 'Witr',
    type: PrayerType.voluntary,
    time: TimeOfDay(hour: 21, minute: 0),
    isTracked: false,
  ),
];
