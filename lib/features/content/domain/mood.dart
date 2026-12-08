/// Real-life states a card can speak to.
enum Mood {
  anxiety('Anxiety'),
  stress('Stress'),
  relief('Relief'),
  gratitude('Gratitude'),
  forgiveness('Forgiveness'),
  protection('Protection'),
  sleep('Before Sleep'),
  travel('Travel'),
  focus('Focus'),
  character('Character'),
  prayer('Prayer'),
  family('Family & Home'),
  healing('Healing'),
  daily('Daily Life');

  const Mood(this.label);

  final String label;
}
