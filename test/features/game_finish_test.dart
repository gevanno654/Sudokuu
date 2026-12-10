import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sudokuu/data/models/difficulty.dart';
import 'package:sudokuu/data/models/game_session.dart';
import 'package:sudokuu/features/game/game_screen.dart';
import 'package:sudokuu/features/game/widgets/pause_sheet.dart';
import 'package:sudokuu/features/game/widgets/tools_row.dart';
import 'package:sudokuu/state/game_controller.dart';

import '../helpers/fixtures.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('notes badge toggles and hint count decrements', (tester) async {
    final c = GameController(session: fixtureSession());
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: ToolsRow(controller: c))),
    );
    expect(find.text('OFF'), findsOneWidget);
    await tester.tap(find.text('Catatan'));
    await tester.pump();
    expect(find.text('ON'), findsOneWidget);
    expect(c.notesMode, isTrue);
    await tester.tap(find.text('Petunjuk'));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('pause sheet shows difficulty, time, and mistakes', (tester) async {
    final c = GameController(session: fixtureSession(mistakes: 1));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  showPauseSheet(context, controller: c, onExit: () {}),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Permainan Dijeda'), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);
  });

  testWidgets('settings route pauses the clock', (tester) async {
    final app = await testApp();
    final session = await app.startClassic(Difficulty.medium);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(home: GameScreen(session: session)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('00:00'), findsNothing);
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('00:00'), findsOneWidget);
  });

  testWidgets('win sheet appears when the last cell is filled', (tester) async {
    final app = await testApp();
    final solution = List<int>.filled(81, 1);
    final puzzle = List<int>.from(solution)..[2] = 0;
    final session = fixtureSession(puzzle: puzzle, solution: solution);
    await app.saveSession(session);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(home: GameScreen(session: session)),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('cell-2')));
    await tester.tap(find.byKey(const ValueKey('num-1')));
    await tester.pumpAndSettle();
    expect(find.text('Permainan Selesai!'), findsOneWidget);
    expect(find.text('Main Lagi'), findsOneWidget);
  });

  testWidgets('stage win offers the next stage and starts it', (tester) async {
    final app = await testApp();
    final solution = List<int>.filled(81, 1);
    final puzzle = List<int>.from(solution)..[4] = 0;
    final session = fixtureSession(
      mode: GameMode.stage,
      level: 1,
      stage: 1,
      puzzle: puzzle,
      solution: solution,
    );
    await app.saveSession(session);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(home: GameScreen(session: session)),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('cell-4')));
    await tester.tap(find.byKey(const ValueKey('num-1')));
    await tester.pumpAndSettle();
    expect(find.text('Stage Selesai!'), findsOneWidget);
    expect(find.text('Stage Berikutnya'), findsOneWidget);
    expect(app.progress.monthlyPoints, greaterThan(0));

    await tester.tap(find.text('Stage Berikutnya'));
    await tester.pumpAndSettle();
    expect(find.text('Stage Selesai!'), findsNothing);
    expect(app.session?.stage, 2);
  });

  testWidgets('third mistake shows the lose sheet and retry restarts', (tester) async {
    final app = await testApp();
    final session = fixtureSession(
      mode: GameMode.stage,
      level: 2,
      stage: 5,
      mistakes: 2,
    );
    await app.saveSession(session);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(home: GameScreen(session: session)),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('cell-3')));
    await tester.tap(find.byKey(const ValueKey('num-9')));
    await tester.pumpAndSettle();
    expect(find.text('Permainan Berakhir'), findsOneWidget);
    expect(app.session, isNull);

    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Permainan Berakhir'), findsNothing);
    expect(app.session?.stage, 5);
    expect(app.session?.mistakes, 0);
  });
}
