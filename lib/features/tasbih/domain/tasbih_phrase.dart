/// What can be counted on the tasbih. The words, and how many make a round,
/// come from the card of the same dhikr, so they are written only once.
enum TasbihPhrase {
  subhanAllah('SubhanAllah', 'prayer_subhanallah'),
  alhamdulillah('Alhamdulillah', 'prayer_alhamdulillah'),
  allahuAkbar('Allahu Akbar', 'prayer_allahu_akbar'),
  istighfar('Istighfar', 'dhikr_istighfar'),
  subhanAllahiWaBihamdihi(
    'SubhanAllahi wa bihamdihi',
    'dhikr_subhanallahi_wa_bihamdihi',
  ),
  tahlil('La ilaha illallah', 'dhikr_tahlil');

  const TasbihPhrase(this.label, this.cardId);

  final String label;
  final String cardId;
}
