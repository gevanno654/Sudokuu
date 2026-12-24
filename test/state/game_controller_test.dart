import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/core/feedback_service.dart';
import 'package:sudokuu/data/models/settings.dart';
import 'package:sudokuu/engine/sudoku_engine.dart';
import 'package:sudokuu/state/game_controller.dart';

import '../helpers/fixtures.dart';

class _RecordingFeedback extends FeedbackService {
  final events = <String>[];

  @override
  void tap() => events.add('tap');

  @override
  void place() => events.add('place');

  @override
  void error() => events.add('error');

  @override
  void win() => events.add('win');

  @override
  void lose() => events.add('lose');
}

void main() {
  test('given cells cannot be changed and wrong digits persist', () {
    final c = GameController(session: fixtureSession());
    c.selectCell(0);
    c.inputNumber(9);
    expect(c.entries[0], 5);
    c.selectCell(2);
    c.inputNumber(4);
    expect(c.entries[2], 4);
    expect(c.isWrong(2), isTrue);
    expect(c.mistakes, 1);
  });

  test('third mistake ends the game', () {
    final c = GameController(session: fixtureSession());
    for (var i = 2; i <= 4; i++) {
      c.selectCell(i);
      c.inputNumber(9);
    }
    expect(c.mistakes, 3);
    expect(c.status, GameStatus.lost);
  });

  test('third mistake plays the lose sound once after the error sound', () {
    final feedback = _RecordingFeedback();
    final c = GameController(session: fixtureSession(), feedback: feedback);
    for (var i = 2; i <= 4; i++) {
      c.selectCell(i);
      c.inputNumber(9);
    }
    expect(c.status, GameStatus.lost);
    expect(feedback.events.where((event) => event == 'error').length, 3);
    expect(feedback.events.where((event) => event == 'lose').length, 1);
    expect(feedback.events.last, 'lose');
  });

  test('notes toggle and auto-clear peers on a correct placement', () {
    final solution = List<int>.filled(81, 1)
      ..[0] = 5
      ..[1] = 3
      ..[10] = 4;
    final c = GameController(session: fixtureSession(solution: solution));
    c.selectCell(2);
    c.toggleNotesMode();
    c.inputNumber(4);
    c.inputNumber(7);
    expect(c.notesFor(2), [4, 7]);
    c.toggleNotesMode();
    c.selectCell(10);
    c.inputNumber(4); // correct, same box as cell 2
    expect(c.notesFor(2), [7]);
  });

  test('peer notes are always cleared on a correct placement', () {
    final solution = List<int>.filled(81, 1)
      ..[0] = 5
      ..[1] = 3
      ..[10] = 4;
    final c = GameController(session: fixtureSession(solution: solution));
    c.selectCell(2);
    c.toggleNotesMode();
    c.inputNumber(4);
    c.toggleNotesMode();
    c.selectCell(10);
    c.inputNumber(4);
    expect(c.notesFor(2), isEmpty);
  });

  test('same-value highlight respects the setting', () {
    final entries = List<int>.filled(81, 0)
      ..[2] = 4
      ..[10] = 4;
    final on = GameController(session: fixtureSession(entries: entries));
    on.selectCell(2);
    expect(on.isSameValue(10), isTrue);
    final off = GameController(
      session: fixtureSession(entries: entries),
      settings: const Settings(highlightSame: false),
    );
    off.selectCell(2);
    expect(off.isSameValue(10), isFalse);
  });

  test('hint fills the selected cell and decrements the counter', () {
    final c = GameController(session: fixtureSession());
    c.selectCell(2);
    expect(c.useHint(), isTrue);
    expect(c.entries[2], 1);
    expect(c.hintsLeft, 2);
    expect(c.mistakes, 0);
  });

  test('filling the last empty cell wins', () {
    final solution = List<int>.filled(81, 1);
    final puzzle = List<int>.from(solution)..[2] = 0;
    final c = GameController(
      session: fixtureSession(puzzle: puzzle, solution: solution),
    );
    c.selectCell(2);
    c.inputNumber(1);
    expect(c.status, GameStatus.won);
    expect(c.flashEvent, 1);
    expect(c.flashCells.length, 81);
    expect(c.flashCells, containsAll(List<int>.generate(81, (index) => index)));
  });

  test('timer ticks only while playing and not paused', () {
    final c = GameController(session: fixtureSession());
    c.tick();
    expect(c.elapsedSeconds, 1);
    c.pause();
    c.tick();
    expect(c.elapsedSeconds, 1);
    c.resume();
    c.tick();
    expect(c.elapsedSeconds, 2);
  });

  test('toSession captures board, notes, timer, mistakes, and hints', () {
    final c = GameController(session: fixtureSession());
    c.selectCell(2);
    c.inputNumber(4);
    final s = c.toSession();
    expect(s.entries[2], 4);
    expect(s.mistakes, 1);
    expect(s.hintsLeft, 3);
  });

  test(
    'pressing the same wrong digit again clears it without a new mistake',
    () {
      final c = GameController(session: fixtureSession());
      c.selectCell(2);
      c.inputNumber(9);
      expect(c.mistakes, 1);
      c.inputNumber(9);
      expect(c.entries[2], 0);
      expect(c.mistakes, 1);
      c.inputNumber(9);
      expect(c.entries[2], 9);
      expect(c.mistakes, 2);
    },
  );

  test('a different wrong digit replaces and adds a mistake', () {
    final c = GameController(session: fixtureSession());
    c.selectCell(2);
    c.inputNumber(9);
    c.inputNumber(8);
    expect(c.entries[2], 8);
    expect(c.mistakes, 2);
  });

  test('a correct entry is locked against other digits and erase', () {
    final c = GameController(session: fixtureSession());
    c.selectCell(2);
    c.inputNumber(1);
    expect(c.isLocked(2), isTrue);
    expect(c.canEraseSelected, isFalse);
    c.inputNumber(9);
    c.erase();
    expect(c.entries[2], 1);
    expect(c.mistakes, 0);
  });

  test('erase still clears wrong entries and notes', () {
    final c = GameController(session: fixtureSession());
    c.selectCell(2);
    c.inputNumber(9);
    c.erase();
    expect(c.entries[2], 0);
    c.toggleNotesMode();
    c.inputNumber(4);
    c.toggleNotesMode();
    expect(c.canEraseSelected, isTrue);
    c.erase();
    expect(c.notesFor(2), isEmpty);
  });

  test('a digit is complete when all nine of its solution cells hold it', () {
    final solution = SudokuEngine.generateSolution(Random(5));
    final ones = [
      for (var i = 0; i < 81; i++)
        if (solution[i] == 1) i,
    ];
    final other = solution.indexOf(2);
    final puzzle = List<int>.of(solution)
      ..[ones.last] = 0
      ..[other] = 0;
    final c = GameController(
      session: fixtureSession(puzzle: puzzle, solution: solution),
    );
    expect(c.isDigitComplete(1), isFalse);
    c.selectCell(ones.last);
    c.inputNumber(1);
    expect(c.isDigitComplete(1), isTrue);
    expect(c.status, GameStatus.playing);
  });

  test('completing all copies of a digit lights its nine cells', () {
    final solution = SudokuEngine.generateSolution(Random(7));
    final ones = [
      for (var i = 0; i < 81; i++)
        if (solution[i] == 1) i,
    ];
    final puzzle = List<int>.filled(81, 0);
    for (final index in ones.take(8)) {
      puzzle[index] = 1;
    }
    final c = GameController(
      session: fixtureSession(puzzle: puzzle, solution: solution),
    );
    c.selectCell(ones.last);
    c.inputNumber(1);
    expect(c.status, GameStatus.playing);
    expect(c.isDigitComplete(1), isTrue);
    expect(c.flashEvent, 1);
    expect(c.flashCells.toSet(), ones.toSet());
  });

  test('applySettings keeps the board and timer', () {
    final c = GameController(session: fixtureSession(elapsedSeconds: 12));
    c.selectCell(2);
    c.inputNumber(1);
    c.applySettings(const Settings(darkMode: true));
    expect(c.entries[2], 1);
    expect(c.elapsedSeconds, 12);
  });

  test('completing a row records the cells and bumps the event', () {
    final solution = List<int>.filled(81, 1);
    final puzzle = List<int>.filled(81, 1)..[0] = 0;
    final c = GameController(
      session: fixtureSession(puzzle: puzzle, solution: solution),
    );
    expect(c.flashEvent, 0);
    c.selectCell(0);
    c.inputNumber(1);
    expect(c.flashEvent, 1);
    expect(c.flashCells, containsAll([0, 1, 2, 3, 4, 5, 6, 7, 8]));
  });

  test('a placement that fills the last cell flashes all 81 cells', () {
    final solution = List<int>.filled(81, 1);
    final puzzle = List<int>.filled(81, 1)..[0] = 0;
    final c = GameController(
      session: fixtureSession(puzzle: puzzle, solution: solution),
    );
    c.selectCell(0);
    c.inputNumber(1);
    expect(c.status, GameStatus.won);
    expect(c.flashEvent, 1);
    expect(c.flashCells.length, 81);
  });

  test('units take priority over a completed digit', () {
    final solution = SudokuEngine.generateSolution(Random(5));
    const target = 8; // Top-right cell, shared by row 0 and the top-right box.
    const blocker = 35; // Keeps column 8 from completing as well.
    final puzzle = List<int>.of(solution)
      ..[target] = 0
      ..[blocker] = 0;
    final c = GameController(
      session: fixtureSession(puzzle: puzzle, solution: solution),
    );
    c.selectCell(target);
    c.inputNumber(solution[target]);
    final expected = <int>{
      for (var i = 0; i < 9; i++) i,
      6,
      7,
      8,
      15,
      16,
      17,
      24,
      25,
      26,
    };
    final digitOutsideUnits = List<int>.generate(81, (index) => index)
        .firstWhere(
          (index) =>
              solution[index] == solution[target] &&
              index != target &&
              index ~/ 9 > 2,
        );
    expect(c.flashEvent, 1);
    expect(c.flashCells.toSet(), expected);
    expect(c.flashCells, isNot(contains(digitOutsideUnits)));
    expect(c.flashCells, isNot(contains(blocker)));
  });

  test('a row, column, and box flash without the completed digit', () {
    final solution = SudokuEngine.generateSolution(Random(6));
    const target = 9; // Shared by row 1, column 0, and the top-left box.
    // Leave one cell outside those units empty with a different digit so the
    // game keeps running and the target digit itself completes.
    final blocker = List<int>.generate(81, (index) => index).firstWhere(
      (index) =>
          index ~/ 9 != 1 &&
          index % 9 != 0 &&
          !(index < 27 && index % 9 < 3) &&
          solution[index] != solution[target],
    );
    final puzzle = List<int>.of(solution)
      ..[target] = 0
      ..[blocker] = 0;
    final c = GameController(
      session: fixtureSession(puzzle: puzzle, solution: solution),
    );
    c.selectCell(target);
    c.inputNumber(solution[target]);
    final expected = <int>{
      9,
      10,
      11,
      12,
      13,
      14,
      15,
      16,
      17,
      0,
      18,
      27,
      36,
      45,
      54,
      63,
      72,
      1,
      2,
      19,
      20,
    };
    final digitOutsideUnits = List<int>.generate(81, (index) => index)
        .firstWhere(
          (index) =>
              solution[index] == solution[target] && !expected.contains(index),
        );
    expect(c.flashEvent, 1);
    expect(c.flashCells.toSet(), expected);
    expect(c.flashCells, isNot(contains(digitOutsideUnits)));
    expect(c.flashCells, isNot(contains(blocker)));
  });

  test('an incomplete unit does not bump the event', () {
    final c = GameController(session: fixtureSession());
    c.selectCell(2);
    c.inputNumber(1);
    expect(c.flashEvent, 0);
    expect(c.flashCells, isEmpty);
  });

  test('a hint that completes a row also flashes', () {
    final solution = List<int>.filled(81, 1);
    final puzzle = List<int>.filled(81, 1)..[0] = 0;
    final c = GameController(
      session: fixtureSession(puzzle: puzzle, solution: solution),
    );
    c.selectCell(0);
    expect(c.useHint(), isTrue);
    expect(c.flashEvent, 1);
    expect(c.flashCells, contains(0));
  });
}
