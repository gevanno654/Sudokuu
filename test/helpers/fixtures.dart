import 'package:sudokuu/data/models/difficulty.dart';
import 'package:sudokuu/data/models/game_session.dart';
import 'package:sudokuu/engine/puzzle_generator.dart';

/// A deterministic puzzle with no givens and every solution cell set to 1.
Future<GeneratedPuzzle> fakePuzzle(Difficulty difficulty, int seed) async {
  return GeneratedPuzzle(
    givens: List<int>.filled(81, 0),
    solution: List<int>.filled(81, 1),
    difficulty: difficulty,
  );
}

/// A session with two givens (5 and 3) and 1 as the solution for every
/// remaining cell. Overrides replace the whole 81-length list.
GameSession fixtureSession({
  int mistakes = 0,
  int elapsedSeconds = 0,
  int hintsLeft = 3,
  GameMode mode = GameMode.classic,
  Difficulty difficulty = Difficulty.medium,
  int level = 0,
  int stage = 0,
  List<int>? entries,
  List<int>? notes,
  List<int>? puzzle,
  List<int>? solution,
}) {
  final defaultSolution = List<int>.filled(81, 1);
  defaultSolution[0] = 5;
  defaultSolution[1] = 3;
  final defaultPuzzle = List<int>.filled(81, 0);
  defaultPuzzle[0] = 5;
  defaultPuzzle[1] = 3;
  return GameSession(
    mode: mode,
    level: level,
    stage: stage,
    difficulty: difficulty,
    puzzle: puzzle ?? defaultPuzzle,
    solution: solution ?? defaultSolution,
    entries: entries ?? List<int>.filled(81, 0),
    notes: notes ?? List<int>.filled(81, 0),
    mistakes: mistakes,
    elapsedSeconds: elapsedSeconds,
    hintsLeft: hintsLeft,
    updatedAt: DateTime(2026, 12, 10),
  );
}