import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sudokuu/data/models/difficulty.dart';
import 'package:sudokuu/features/game/game_screen.dart';
import 'package:sudokuu/features/game/widgets/status_strip.dart';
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
        child: MaterialApp(home: GameScreen(session: session)),
      ),
    );
    expect(find.byKey(const ValueKey('cell-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('cell-80')), findsOneWidget);
    final state = tester.state<GameScreenState>(find.byType(GameScreen));
    await tester.tap(find.byKey(const ValueKey('cell-2')));
    await tester.pump();
    expect(state.controller.selectedIndex, 2);
  });

  testWidgets('number pad enters a value and a wrong value counts a mistake',
      (tester) async {
    final app = await testApp();
    final session = await app.startClassic(Difficulty.medium);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(home: GameScreen(session: session)),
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
        child: MaterialApp(home: GameScreen(session: session)),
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
        child: MaterialApp(home: GameScreen(session: session)),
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
      MaterialApp(home: Scaffold(body: StatusStrip(controller: controller))),
    );
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
  });
}