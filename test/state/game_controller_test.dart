import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/data/models/settings.dart';
import 'package:sudokuu/state/game_controller.dart';

import '../helpers/fixtures.dart';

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

  test('auto-clear can be disabled', () {
    final solution = List<int>.filled(81, 1)
      ..[0] = 5
      ..[1] = 3
      ..[10] = 4;
    final c = GameController(
      session: fixtureSession(solution: solution),
      settings: const Settings(autoClearNotes: false),
    );
    c.selectCell(2);
    c.toggleNotesMode();
    c.inputNumber(4);
    c.toggleNotesMode();
    c.selectCell(10);
    c.inputNumber(4);
    expect(c.notesFor(2), [4]);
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

  test('re-entering the same wrong digit does not add a mistake', () {
    final c = GameController(session: fixtureSession());
    c.selectCell(2);
    c.inputNumber(9);
    expect(c.mistakes, 1);
    c.inputNumber(9);
    expect(c.mistakes, 1);
    c.inputNumber(8);
    expect(c.mistakes, 2);
    expect(c.entries[2], 8);
  });

  test('applySettings changes rules without resetting the board', () {
    final solution = List<int>.filled(81, 1)
      ..[0] = 5
      ..[1] = 3
      ..[10] = 4;
    final c = GameController(
      session: fixtureSession(solution: solution),
      settings: const Settings(autoClearNotes: false),
    );
    c.selectCell(2);
    c.toggleNotesMode();
    c.inputNumber(4);
    c.toggleNotesMode();
    c.applySettings(const Settings(autoClearNotes: true));
    c.selectCell(10);
    c.inputNumber(4);
    expect(c.notesFor(2), isEmpty);
    expect(c.entries[10], 4);
  });
}
