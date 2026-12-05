/// Adhkar sets a card can belong to.
enum RoutineKind {
  morning('Morning Adhkar'),
  evening('Evening Adhkar'),
  sleep('Before Sleep'),
  afterPrayer(
    'After Prayer',
    repeatsThroughDay: true,
    sequence: [
      'prayer_astaghfirullah',
      'prayer_antas_salam',
      'dua_remember_and_thank',
      'prayer_subhanallah',
      'prayer_alhamdulillah',
      'prayer_allahu_akbar',
      'prayer_tahlil',
      'quran_ayat_al_kursi',
    ],
  );

  const RoutineKind(
    this.title, {
    this.repeatsThroughDay = false,
    this.sequence = const [],
  });

  final String title;

  /// Recited more than once a day, so finishing it is not final.
  final bool repeatsThroughDay;

  /// Card ids in the order they are recited, where that differs from the
  /// order of the library.
  final List<String> sequence;
}
