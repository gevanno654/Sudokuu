/// The four classic difficulties.
///
/// `givensTarget` is the default number of prefilled cells, while
/// `givensMin`/`givensMax` bound what the generator may produce.
/// `stageWeight` is the percentage used by the 30-stage pool: only medium,
/// hard, and expert appear there, at 20/40/40.
enum Difficulty {
  easy('Mudah', 38, 38, 42, 50, 0),
  medium('Sedang', 32, 32, 36, 100, 20),
  hard('Sulit', 27, 27, 31, 180, 40),
  expert('Ahli', 23, 23, 26, 300, 40);

  const Difficulty(
    this.label,
    this.givensTarget,
    this.givensMin,
    this.givensMax,
    this.points,
    this.stageWeight,
  );

  final String label;
  final int givensTarget;
  final int givensMin;
  final int givensMax;
  final int points;
  final int stageWeight;

  /// Whether this difficulty can be drawn for a campaign stage.
  bool get inStagePool => stageWeight > 0;

  static Difficulty fromName(String name) => values.firstWhere(
        (difficulty) => difficulty.name == name,
        orElse: () =>
            throw ArgumentError.value(name, 'name', 'Unknown difficulty'),
      );
}