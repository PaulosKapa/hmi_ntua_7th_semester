/// Τα 4 στάδια εξέλιξης του χαρακτήρα και οι πόντοι που ξεκλειδώνουν το καθένα.
enum Stage {
  beginner(1, 'Αρχάριος', 0),
  active(2, 'Ενεργός', 100),
  athletic(3, 'Αθλητικός', 200),
  champion(4, 'Πρωταθλητής', 400);

  const Stage(this.number, this.title, this.requiredPoints);

  final int number;
  final String title;
  final int requiredPoints;

  /// Το επόμενο στάδιο, ή null στο τελευταίο.
  Stage? get next => this == values.last ? null : values[index + 1];

  static Stage forPoints(int points) =>
      values.lastWhere((s) => points >= s.requiredPoints, orElse: () => beginner);
}
