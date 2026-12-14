import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/engine/logical_solver.dart';
import 'package:sudokuu/engine/sudoku_engine.dart';

void main() {
  test('fills a nearly complete grid with a basic single', () {
    final solution = SudokuEngine.generateSolution(Random(1));
    final givens = List<int>.of(solution)..[40] = 0;
    expect(LogicalSolver.basicLogicSolvedCount(givens), 1);
  });

  test('cannot finish a puzzle that needs advanced techniques', () {
    const hardest =
        '800000000003600000070090200050007000000045700000100030001000068008500010090000400';
    final givens = hardest.split('').map(int.parse).toList();
    expect(LogicalSolver.basicLogicSolvedCount(givens), lessThan(58));
    expect(
      LogicalSolver.basicLogicSolvedCount(givens),
      LogicalSolver.basicLogicSolvedCount(givens),
    );
  });

  test('an empty-cell-free grid scores zero', () {
    final solution = SudokuEngine.generateSolution(Random(2));
    expect(LogicalSolver.basicLogicSolvedCount(solution), 0);
  });
}
