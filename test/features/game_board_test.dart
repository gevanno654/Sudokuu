import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sudokuu/core/app_colors.dart';
import 'package:sudokuu/core/app_theme.dart';
import 'package:sudokuu/data/models/difficulty.dart';
import 'package:sudokuu/data/models/settings.dart';
import 'package:sudokuu/engine/sudoku_engine.dart';
import 'package:sudokuu/features/game/game_screen.dart';
import 'package:sudokuu/features/game/widgets/number_pad.dart';
import 'package:sudokuu/features/game/widgets/status_strip.dart';
import 'package:sudokuu/features/game/widgets/sudoku_board.dart';
import 'package:sudokuu/features/game/widgets/tools_row.dart';
import 'package:sudokuu/state/game_controller.dart';

import '../helpers/fixtures.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('renders 81 cells and selects on tap', (tester) async {
    final app = await testApp();
    final session = await app.startClassic(Difficulty.medium);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: GameScreen(session: session),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('cell-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('cell-80')), findsOneWidget);
    final state = tester.state<GameScreenState>(find.byType(GameScreen));
    await tester.tap(find.byKey(const ValueKey('cell-2')));
    await tester.pump();
    expect(state.controller.selectedIndex, 2);
  });

  testWidgets('number pad enters a value and a wrong value counts a mistake', (
    tester,
  ) async {
    final app = await testApp();
    final session = await app.startClassic(Difficulty.medium);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: GameScreen(session: session),
        ),
      ),
    );
    final state = tester.state<GameScreenState>(find.byType(GameScreen));
    await tester.tap(find.byKey(const ValueKey('cell-2')));
    await tester.tap(find.byKey(const ValueKey('num-9')));
    await tester.pump();
    expect(state.controller.entries[2], 9);
    expect(state.controller.mistakes, 1);
  });

  testWidgets('resumes a saved session with entries and timer', (tester) async {
    final app = await testApp();
    final entries = List<int>.filled(81, 0)..[2] = 1;
    final session = fixtureSession(entries: entries, elapsedSeconds: 42);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: GameScreen(session: session),
        ),
      ),
    );
    expect(find.text('00:42'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
  });

  testWidgets('background pauses the clock', (tester) async {
    final app = await testApp();
    final session = await app.startClassic(Difficulty.medium);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: GameScreen(session: session),
        ),
      ),
    );
    final state = tester.state<GameScreenState>(find.byType(GameScreen));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 2));
    expect(state.controller.isPaused, isTrue);
    expect(state.controller.elapsedSeconds, 0);
  });

  testWidgets('status strip shows mistakes and time', (tester) async {
    final controller = GameController(session: fixtureSession(mistakes: 1));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: StatusStrip(controller: controller)),
      ),
    );
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
  });

  testWidgets('player digits use the player color while givens stay neutral', (
    tester,
  ) async {
    final entries = List<int>.filled(81, 0)..[2] = 1;
    final controller = GameController(
      session: fixtureSession(entries: entries),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: SudokuBoard(controller: controller)),
      ),
    );
    final context = tester.element(find.byType(SudokuBoard));
    final text = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('cell-2')),
        matching: find.text('1'),
      ),
    );
    expect(text.style?.color, AppColors.of(context).playerDigit);
  });

  testWidgets('a row, column, and box completion light up together', (
    tester,
  ) async {
    final solution = SudokuEngine.generateSolution(Random(6));
    const target = 9; // Shared by row 1, column 0, and the top-left box.
    const blocker = 40; // Keeps the game running after the placement.
    final puzzle = List<int>.of(solution)
      ..[target] = 0
      ..[blocker] = 0;
    final controller = GameController(
      session: fixtureSession(puzzle: puzzle, solution: solution),
      settings: const Settings(highlightSame: false),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: SudokuBoard(controller: controller)),
      ),
    );
    controller.selectCell(target);
    controller.inputNumber(solution[target]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 150));
    final context = tester.element(find.byType(SudokuBoard));
    final flashColor = AppColors.of(context).flashContainer;
    expect(
      tester
          .widget<FadeTransition>(find.byKey(const ValueKey('flash-overlay')))
          .opacity
          .value,
      1,
    );
    for (final index in [1, 12, 27]) {
      final cell = tester.widget<ColoredBox>(
        find.byKey(ValueKey('flash-bg-$index')),
      );
      expect(cell.color, flashColor);
    }
    expect(find.byKey(const ValueKey('flash-bg-$blocker')), findsNothing);
    final rowText = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('flash-bg-12')),
        matching: find.text('${solution[12]}'),
      ),
    );
    expect(rowText.style?.color, Colors.white);
    final untouched = tester.widget<Material>(
      find.byKey(const ValueKey('cell-bg-$blocker')),
    );
    expect(
      untouched.color,
      Theme.of(context).colorScheme.surfaceContainerLowest,
    );
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.byKey(const ValueKey('flash-overlay')), findsNothing);
    for (final index in [1, 12, 27]) {
      final material = tester.widget<Material>(
        find.byKey(ValueKey('cell-bg-$index')),
      );
      expect(material.color, Theme.of(context).colorScheme.surfaceContainerLow);
    }
  });

  testWidgets('winning makes every cell light up', (tester) async {
    final solution = List<int>.filled(81, 1);
    final puzzle = List<int>.from(solution)..[40] = 0;
    final controller = GameController(
      session: fixtureSession(puzzle: puzzle, solution: solution),
      settings: const Settings(highlightSame: false),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: SudokuBoard(controller: controller)),
      ),
    );
    controller.selectCell(40);
    controller.inputNumber(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 150));
    final context = tester.element(find.byType(SudokuBoard));
    final flashColor = AppColors.of(context).flashContainer;
    expect(
      tester
          .widget<FadeTransition>(find.byKey(const ValueKey('flash-overlay')))
          .opacity
          .value,
      1,
    );
    for (var index = 0; index < 81; index++) {
      final cell = tester.widget<ColoredBox>(
        find.byKey(ValueKey('flash-bg-$index')),
      );
      expect(cell.color, flashColor);
    }
  });

  testWidgets('units suppress the completed digit flash', (tester) async {
    final solution = SudokuEngine.generateSolution(Random(5));
    const target = 8; // Row 0 and the top-right box.
    const blocker = 35; // Keeps column 8 from completing.
    final puzzle = List<int>.of(solution)
      ..[target] = 0
      ..[blocker] = 0;
    final controller = GameController(
      session: fixtureSession(puzzle: puzzle, solution: solution),
      settings: const Settings(highlightSame: false),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: SudokuBoard(controller: controller)),
      ),
    );
    controller.selectCell(target);
    controller.inputNumber(solution[target]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 150));
    final context = tester.element(find.byType(SudokuBoard));
    final flashColor = AppColors.of(context).flashContainer;
    final digitOutsideUnits = List<int>.generate(81, (index) => index)
        .firstWhere(
          (index) =>
              solution[index] == solution[target] &&
              index != target &&
              index ~/ 9 > 2,
        );
    expect(
      tester
          .widget<FadeTransition>(find.byKey(const ValueKey('flash-overlay')))
          .opacity
          .value,
      1,
    );
    for (final index in [0, 16]) {
      final cell = tester.widget<ColoredBox>(
        find.byKey(ValueKey('flash-bg-$index')),
      );
      expect(cell.color, flashColor);
    }
    expect(find.byKey(ValueKey('flash-bg-$digitOutsideUnits')), findsNothing);
  });

  testWidgets('completing all copies of a digit lights its nine cells', (
    tester,
  ) async {
    final solution = SudokuEngine.generateSolution(Random(7));
    final ones = [
      for (var i = 0; i < 81; i++)
        if (solution[i] == 1) i,
    ];
    final puzzle = List<int>.filled(81, 0);
    for (final index in ones.take(8)) {
      puzzle[index] = 1;
    }
    final controller = GameController(
      session: fixtureSession(puzzle: puzzle, solution: solution),
      settings: const Settings(highlightSame: false),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: SudokuBoard(controller: controller)),
      ),
    );
    controller.selectCell(ones.last);
    controller.inputNumber(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 150));
    final context = tester.element(find.byType(SudokuBoard));
    final flashColor = AppColors.of(context).flashContainer;
    expect(
      tester
          .widget<FadeTransition>(find.byKey(const ValueKey('flash-overlay')))
          .opacity
          .value,
      1,
    );
    for (final index in ones) {
      final cell = tester.widget<ColoredBox>(
        find.byKey(ValueKey('flash-bg-$index')),
      );
      expect(cell.color, flashColor);
    }
    final other = List<int>.generate(
      81,
      (index) => index,
    ).firstWhere((index) => solution[index] != 1);
    expect(find.byKey(ValueKey('flash-bg-$other')), findsNothing);
  });

  testWidgets('a completed digit disappears without moving other keys', (
    tester,
  ) async {
    // A valid solution with one cell of digit 1 still empty and another empty
    // cell of a different digit, so completing the 1s does not win the game.
    final solution = SudokuEngine.generateSolution(Random(4));
    final ones = [
      for (var i = 0; i < 81; i++)
        if (solution[i] == 1) i,
    ];
    final other = solution.indexOf(2);
    final puzzle = List<int>.of(solution)
      ..[ones.last] = 0
      ..[other] = 0;
    final controller = GameController(
      session: fixtureSession(puzzle: puzzle, solution: solution),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              ToolsRow(controller: controller),
              NumberPad(controller: controller),
            ],
          ),
        ),
      ),
    );
    final before = tester.getCenter(find.byKey(const ValueKey('num-2')));
    controller.selectCell(ones.last);
    controller.inputNumber(1);
    await tester.pump();
    expect(controller.status, GameStatus.playing);
    expect(find.byKey(const ValueKey('num-1')), findsNothing);
    expect(find.byKey(const ValueKey('num-2')), findsOneWidget);
    expect(tester.getCenter(find.byKey(const ValueKey('num-2'))), before);

    controller.toggleNotesMode();
    await tester.pump();
    expect(find.byKey(const ValueKey('num-1')), findsNothing);
  });

  testWidgets('erase is disabled for a locked correct cell', (tester) async {
    final entries = List<int>.filled(81, 0)..[2] = 1;
    final controller = GameController(
      session: fixtureSession(entries: entries),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              ToolsRow(controller: controller),
              NumberPad(controller: controller),
            ],
          ),
        ),
      ),
    );
    controller.selectCell(2);
    await tester.pump();
    expect(controller.canEraseSelected, isFalse);
    await tester.tap(find.text('Hapus'));
    await tester.pump();
    expect(controller.entries[2], 1);
    await tester.tap(find.byKey(const ValueKey('num-2')));
    await tester.pump();
    expect(controller.entries[2], 1);
  });
}
