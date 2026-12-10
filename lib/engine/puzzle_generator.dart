import 'dart:math';

import '../data/models/difficulty.dart';
import 'sudoku_engine.dart';

/// A puzzle with its solution and target difficulty.
class GeneratedPuzzle {
  const GeneratedPuzzle({
    required this.givens,
    required this.solution,
    required this.difficulty,
  });

  final List<int> givens;
  final List<int> solution;
  final Difficulty difficulty;

  int get givensCount => givens.where((value) => value != 0).length;
}

/// Deterministic, unique-solution puzzle generator.
///
/// The same seed always produces the same puzzle because the attempt count,
/// random draws, and cell order are all fixed. There is no clock-based cutoff.
class PuzzleGenerator {
  static GeneratedPuzzle generate({
    required Difficulty difficulty,
    required int seed,
    int maxAttempts = 12,
  }) {
    GeneratedPuzzle? best;
    final attempts = maxAttempts < 1 ? 1 : maxAttempts;

    for (var attempt = 0; attempt < attempts; attempt++) {
      final random = Random(seed + attempt * 7919);
      final solution = SudokuEngine.generateSolution(random);
      final givens = List<int>.of(solution);
      final positions = List<int>.generate(81, (index) => index)
        ..shuffle(random);
      var remaining = 81;

      for (final position in positions) {
        if (remaining <= difficulty.givensTarget) break;
        final backup = givens[position];
        if (backup == 0) continue;
        givens[position] = 0;
        if (SudokuEngine.countSolutions(givens, limit: 2) == 1) {
          remaining--;
        } else {
          givens[position] = backup;
        }
      }

      final puzzle = GeneratedPuzzle(
        givens: givens,
        solution: solution,
        difficulty: difficulty,
      );
      if (remaining >= difficulty.givensMin &&
          remaining <= difficulty.givensMax) {
        return puzzle;
      }
      if (best == null || puzzle.givensCount < best.givensCount) {
        best = puzzle;
      }
    }

    return best!;
  }
}