import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/data/models/difficulty.dart';
import 'package:sudokuu/engine/logical_solver.dart';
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

  test('pickEasiest prefers the candidate with more basic-logic cells', () {
    final solution = SudokuEngine.generateSolution(Random(3));
    final almostFull = List<int>.of(solution);
    for (final i in [1, 2, 3, 4, 5]) {
      almostFull[i] = 0;
    }
    final easy = GeneratedPuzzle(
      givens: almostFull,
      solution: solution,
      difficulty: Difficulty.expert,
    );
    final hard = GeneratedPuzzle(
      givens: List<int>.filled(81, 0)..[0] = solution[0],
      solution: solution,
      difficulty: Difficulty.expert,
    );
    expect(PuzzleGenerator.pickEasiest([hard, easy], hard), same(easy));
    expect(PuzzleGenerator.pickEasiest([], hard), same(hard));
  });

  test('a generated puzzle reports a valid basic-logic score', () {
    final p = PuzzleGenerator.generate(difficulty: Difficulty.expert, seed: 7);
    final score = LogicalSolver.basicLogicSolvedCount(p.givens);
    expect(score, greaterThanOrEqualTo(0));
    expect(score, lessThanOrEqualTo(81 - p.givensCount));
  });
}