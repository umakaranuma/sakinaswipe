import 'package:flutter/material.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/content/domain/mood.dart';
import 'package:sakina_swipe/features/content/domain/routine_kind.dart';

/// What the user said brings them here. Shapes the "For You" feed.
enum UserIntent {
  calmAnxiety(
    title: 'Calm Anxiety & Stress',
    subtitle: 'Grounding Duas for heavy moments',
    icon: Icons.spa_outlined,
    isPopular: true,
    moods: {Mood.anxiety, Mood.stress, Mood.relief},
  ),
  morningEvening(
    title: 'Morning & Evening Adhkar',
    subtitle: 'Consistent protection at sunrise & dusk',
    icon: Icons.wb_twilight,
    routines: {RoutineKind.morning, RoutineKind.evening},
  ),
  shortHadith(
    title: 'Short Daily Hadith',
    subtitle: 'One clear prophetic wisdom each day',
    icon: Icons.menu_book_outlined,
    types: {ContentType.hadith},
  ),
  gratitudeForgiveness(
    title: 'Gratitude & Forgiveness',
    subtitle: 'Softening the heart with shukr & istighfar',
    icon: Icons.favorite_border,
    moods: {Mood.gratitude, Mood.forgiveness},
  ),
  beforeSleep(
    title: 'Before Sleep Routine',
    subtitle: 'Peaceful bedtime remembrance',
    icon: Icons.nightlight_outlined,
    routines: {RoutineKind.sleep},
  );

  const UserIntent({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.isPopular = false,
    this.moods = const {},
    this.routines = const {},
    this.types = const {},
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isPopular;
  final Set<Mood> moods;
  final Set<RoutineKind> routines;
  final Set<ContentType> types;

  bool matches(ContentCard card) =>
      types.contains(card.type) ||
      card.moods.any(moods.contains) ||
      card.routines.any(routines.contains);
}
