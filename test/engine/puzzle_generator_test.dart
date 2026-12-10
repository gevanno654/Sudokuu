import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/data/models/difficulty.dart';
import 'package:sudokuu/engine/puzzle_generator.dart';
import 'package:sudokuu/engine/sudoku_engine.dart';

void main() {
  test('generates a unique puzzle within the difficulty range', () {
    final p = PuzzleGenerator.generate(difficulty: Difficulty.hard, seed: 7);
    expect(p.givensCount, inInclusiveRange(27, 31));
    expect(SudokuEngine.countSolutions(List.of(p.givens), limit: 2), 1);
    expect(SudokuEngine.solve(List.of(p.givens)), p.solution);
  });

  test('same seed produces the same puzzle', () {
    final a = PuzzleGenerator.generate(difficulty: Difficulty.medium, seed: 123);
    final b = PuzzleGenerator.generate(difficulty: Difficulty.medium, seed: 123);
    expect(a.givens, b.givens);
    expect(a.solution, b.solution);
  });

  test('different seeds produce different puzzles', () {
    final a = PuzzleGenerator.generate(difficulty: Difficulty.medium, seed: 1);
    final b = PuzzleGenerator.generate(difficulty: Difficulty.medium, seed: 2);
    expect(a.givens, isNot(b.givens));
  });

  test('single-attempt fallback still returns a unique puzzle', () {
    final p = PuzzleGenerator.generate(
      difficulty: Difficulty.expert,
      seed: 99,
      maxAttempts: 1,
    );
    expect(SudokuEngine.countSolutions(List.of(p.givens), limit: 2), 1);
    expect(p.givensCount, lessThanOrEqualTo(81));
  });
}