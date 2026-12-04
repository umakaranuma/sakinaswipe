/// Daily Adhkar sets a card can belong to.
enum RoutineKind {
  morning('Morning Adhkar'),
  evening('Evening Adhkar'),
  sleep('Before Sleep');

  const RoutineKind(this.title);

  final String title;
}
