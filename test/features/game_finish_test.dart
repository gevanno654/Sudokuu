import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sudokuu/core/app_constants.dart';
import 'package:sudokuu/core/app_theme.dart';
import 'package:sudokuu/data/models/difficulty.dart';
import 'package:sudokuu/data/models/game_session.dart';
import 'package:sudokuu/data/models/progress.dart';
import 'package:sudokuu/data/models/settings.dart';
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
      MaterialApp(
        home: Scaffold(body: ToolsRow(controller: c)),
      ),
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

  testWidgets('pause sheet shows difficulty, time, and mistakes', (
    tester,
  ) async {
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
        child: MaterialApp(
          theme: AppTheme.light,
          home: GameScreen(session: session),
        ),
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

  testWidgets('back opens the pause dialog instead of leaving the game', (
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

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Permainan Dijeda'), findsOneWidget);
    expect(find.byType(GameScreen), findsOneWidget);
    expect(state.controller.isPaused, isTrue);

    await tester.tap(find.text('Lanjutkan Permainan'));
    await tester.pumpAndSettle();
    expect(state.controller.isPaused, isFalse);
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
        child: MaterialApp(
          theme: AppTheme.light,
          home: GameScreen(session: session),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('cell-2')));
    await tester.tap(find.byKey(const ValueKey('num-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Permainan Selesai!'), findsNothing);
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
        child: MaterialApp(
          theme: AppTheme.light,
          home: GameScreen(session: session),
        ),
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

  testWidgets('third mistake shows the lose sheet and retry restarts', (
    tester,
  ) async {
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
        child: MaterialApp(
          theme: AppTheme.light,
          home: GameScreen(session: session),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('cell-3')));
    await tester.tap(find.byKey(const ValueKey('num-9')));
    await tester.pumpAndSettle();
    expect(find.text('Permainan Berakhir'), findsOneWidget);
    final dialog = find.byType(Dialog);
    expect(
      find.descendant(of: dialog, matching: find.text('Waktu')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('Kesalahan')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('3 / 3')),
      findsOneWidget,
    );
    expect(app.session, isNull);

    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Permainan Berakhir'), findsNothing);
    expect(app.session?.stage, 5);
    expect(app.session?.mistakes, 0);
  });

  testWidgets('winning stage 30 celebrates the trophy and does not start '
      'stage 31', (tester) async {
    final app = await testApp();
    final solution = List<int>.filled(81, 1);
    final puzzle = List<int>.from(solution)..[4] = 0;
    final session = fixtureSession(
      mode: GameMode.stage,
      level: 1,
      stage: 30,
      puzzle: puzzle,
      solution: solution,
    );
    await app.saveSession(session);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: GameScreen(session: session),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('cell-4')));
    await tester.tap(find.byKey(const ValueKey('num-1')));
    await tester.pumpAndSettle();

    expect(find.text('Stage Selesai!'), findsOneWidget);
    expect(find.text('Selesai Level'), findsOneWidget);
    expect(find.text('Piala Perunggu diraih!'), findsOneWidget);
    expect(find.text('Stage Berikutnya'), findsNothing);

    await tester.tap(find.text('Selesai Level'));
    await tester.pumpAndSettle();
    expect(find.text('Stage Selesai!'), findsNothing);
    expect(app.session, isNull);
    expect(app.progress.completedStages(1), 30);
    expect(app.progress.isLevelComplete(1), isTrue);
  });

  testWidgets(
    'backgrounding pauses and returning resumes an auto-paused game',
    (tester) async {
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

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(state.controller.isPaused, isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(state.controller.isPaused, isFalse);

      state.controller.pause();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(
        state.controller.isPaused,
        isTrue,
        reason: 'a manual pause must survive returning to the app',
      );
    },
  );

  testWidgets('a move is saved immediately', (tester) async {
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
    await tester.tap(find.byKey(const ValueKey('cell-2')));
    await tester.tap(find.byKey(const ValueKey('num-1')));
    await tester.pump();
    expect(app.session?.entries[2], 1);
  });

  testWidgets('settings changed while playing apply to the running board', (
    tester,
  ) async {
    final app = await testApp();
    final entries = List<int>.filled(81, 0)
      ..[2] = 4
      ..[10] = 4;
    final session = fixtureSession(entries: entries);
    await app.saveSession(session);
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
    state.controller.selectCell(2);
    expect(state.controller.isSameValue(10), isTrue);

    await app.updateSettings(const Settings(highlightSame: false));
    await tester.pump();
    expect(state.controller.isSameValue(10), isFalse);
  });

  testWidgets('replaying a completed stage 30 shows no trophy and returns', (
    tester,
  ) async {
    final app = await testApp(
      progress: const Progress(
        monthlyPoints: 0,
        pointsMonth: '2026-12',
        completedByLevel: {1: 30},
      ),
    );
    final solution = List<int>.filled(81, 1);
    final puzzle = List<int>.from(solution)..[4] = 0;
    final session = fixtureSession(
      mode: GameMode.stage,
      level: 1,
      stage: 30,
      puzzle: puzzle,
      solution: solution,
    );
    await app.saveSession(session);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: GameScreen(session: session),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('cell-4')));
    await tester.tap(find.byKey(const ValueKey('num-1')));
    await tester.pumpAndSettle();

    expect(find.text('Selesai Level'), findsOneWidget);
    expect(find.text('Piala Perunggu diraih!'), findsNothing);
    expect(find.text('Stage Berikutnya'), findsNothing);

    await tester.tap(find.text('Selesai Level'));
    await tester.pumpAndSettle();
    expect(app.session, isNull);
    expect(app.progress.completedStages(1), 30);
  });

  testWidgets('finishing level 10000 shows the end-of-campaign label', (
    tester,
  ) async {
    final app = await testApp();
    final solution = List<int>.filled(81, 1);
    final puzzle = List<int>.from(solution)..[4] = 0;
    final session = fixtureSession(
      mode: GameMode.stage,
      level: kLevelCount,
      stage: kStagesPerLevel,
      puzzle: puzzle,
      solution: solution,
    );
    await app.saveSession(session);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: GameScreen(session: session),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('cell-4')));
    await tester.tap(find.byKey(const ValueKey('num-1')));
    await tester.pumpAndSettle();

    expect(find.text('Semua Level Selesai'), findsOneWidget);
    expect(find.text('Piala Berlian diraih!'), findsOneWidget);
    expect(find.text('Selesai Level'), findsNothing);
  });
}
