import 'dart:isolate';

import '../data/models/difficulty.dart';
import 'puzzle_generator.dart';

/// Generates a puzzle off the UI isolate.
typedef PuzzleFactory = Future<GeneratedPuzzle> Function(
  Difficulty difficulty,
  int seed,
);

class PuzzleService {
  static Future<GeneratedPuzzle> generate({
    required Difficulty difficulty,
    required int seed,
  }) {
    return Isolate.run(
      () => PuzzleGenerator.generate(difficulty: difficulty, seed: seed),
    );
  }
}