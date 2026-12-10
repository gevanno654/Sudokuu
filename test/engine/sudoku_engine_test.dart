import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/engine/sudoku_engine.dart';

const puzzle = [
  5, 3, 0, 0, 7, 0, 0, 0, 0,
  6, 0, 0, 1, 9, 5, 0, 0, 0,
  0, 9, 8, 0, 0, 0, 0, 6, 0,
  8, 0, 0, 0, 6, 0, 0, 0, 3,
  4, 0, 0, 8, 0, 3, 0, 0, 1,
  7, 0, 0, 0, 2, 0, 0, 0, 6,
  0, 6, 0, 0, 0, 0, 2, 8, 0,
  0, 0, 0, 4, 1, 9, 0, 0, 5,
  0, 0, 0, 0, 8, 0, 0, 7, 9,
];

void main() {
  test('solves a valid puzzle and rejects an invalid placement', () {
    final solution = SudokuEngine.solve(List.of(puzzle));
    expect(solution, isNotNull);
    expect(solution!.where((v) => v == 0), isEmpty);
    expect(SudokuEngine.isValidPlacement(puzzle, 2, 4), isTrue);
    expect(SudokuEngine.isValidPlacement(puzzle, 2, 5), isFalse);
  });

  test('counts a unique solution', () {
    expect(SudokuEngine.countSolutions(List.of(puzzle), limit: 2), 1);
    expect(SudokuEngine.countSolutions(List<int>.filled(81, 0), limit: 2), 2);
  });

  test('generated solution is complete and valid', () {
    final solution = SudokuEngine.generateSolution(Random(42));
    expect(solution.length, 81);
    expect(solution.where((v) => v == 0), isEmpty);
    for (var i = 0; i < 81; i++) {
      final value = solution[i];
      solution[i] = 0;
      expect(SudokuEngine.isValidPlacement(solution, i, value), isTrue);
      solution[i] = value;
    }
  });
}