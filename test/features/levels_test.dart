import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sudokuu/core/app_constants.dart';
import 'package:sudokuu/core/app_theme.dart';
import 'package:sudokuu/data/models/game_session.dart';
import 'package:sudokuu/data/models/progress.dart';
import 'package:sudokuu/features/game/game_screen.dart';
import 'package:sudokuu/features/levels/levels_tab.dart';
import 'package:sudokuu/features/levels/widgets/jump_level_dialog.dart';

import '../helpers/fixtures.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('renders exactly 30 stage tiles with completed, active, and '
      'locked states', (tester) async {
    final app = await testApp(
      progress: const Progress(
        monthlyPoints: 1450,
        pointsMonth: '2026-12',
        completedByLevel: {1: 13},
      ),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: LevelsTab()),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('stage-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('stage-30')), findsOneWidget);
    expect(find.byKey(const ValueKey('stage-14')), findsOneWidget);
    expect(find.text('Level 1'), findsOneWidget);
    expect(find.text('13/30'), findsOneWidget);
  });

  testWidgets('next level button moves the slider and locked levels disable '
      'actions', (tester) async {
    final app = await testApp(
      progress: const Progress(
        monthlyPoints: 0,
        pointsMonth: '2026-12',
        completedByLevel: {1: 30},
      ),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: LevelsTab()),
        ),
      ),
    );
    expect(find.text('Level 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Level berikutnya'));
    await tester.pump();
    expect(find.text('Level 3'), findsOneWidget);
    expect(find.text('Selesaikan level sebelumnya'), findsOneWidget);
  });

  testWidgets('jump dialog validates 1..10000', (tester) async {
    int? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showJumpLevelDialog(context, initialLevel: 1);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('jump-input')), '0');
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    await tester.enterText(find.byKey(const ValueKey('jump-input')), '500');
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    expect(result, 500);
  });

  testWidgets('tapping the active stage starts that stage', (tester) async {
    final app = await testApp(
      progress: const Progress(
        monthlyPoints: 0,
        pointsMonth: '2026-12',
        completedByLevel: {1: 13},
      ),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: LevelsTab()),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('stage-14')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(app.session?.level, 1);
    expect(app.session?.stage, 14);
    expect(app.session?.mistakes, 0);
    expect(app.session?.elapsedSeconds, 0);
    expect(find.byType(GameScreen), findsOneWidget);
  });

  testWidgets('locked stage tiles do not start a game', (tester) async {
    final app = await testApp(
      progress: const Progress(
        monthlyPoints: 0,
        pointsMonth: '2026-12',
        completedByLevel: {1: 13},
      ),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: LevelsTab()),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('stage-15')));
    await tester.pump();
    expect(app.session, isNull);
    expect(find.byType(GameScreen), findsNothing);
  });

  testWidgets('tapping the active stage resumes the saved session', (
    tester,
  ) async {
    final saved = fixtureSession(
      mode: GameMode.stage,
      level: 1,
      stage: 14,
      elapsedSeconds: 75,
      mistakes: 2,
    );
    final app = await testApp(
      progress: const Progress(
        monthlyPoints: 0,
        pointsMonth: '2026-12',
        completedByLevel: {1: 13},
      ),
      session: saved,
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: LevelsTab()),
        ),
      ),
    );
    await tester.ensureVisible(find.byKey(const ValueKey('stage-14')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('stage-14')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Ganti permainan tersimpan?'), findsNothing);
    expect(find.byType(GameScreen), findsOneWidget);
    expect(find.text('01:15'), findsOneWidget);
    expect(app.session?.stage, 14);
    expect(app.session?.mistakes, 2);
    expect(app.session?.elapsedSeconds, 75);
  });

  testWidgets('a saved replay in a finished level still offers continue', (
    tester,
  ) async {
    final saved = fixtureSession(
      mode: GameMode.stage,
      level: 1,
      stage: 5,
      elapsedSeconds: 12,
    );
    final app = await testApp(
      progress: const Progress(
        monthlyPoints: 0,
        pointsMonth: '2026-12',
        completedByLevel: {1: 30},
      ),
      session: saved,
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: LevelsTab()),
        ),
      ),
    );
    // Progress.currentLevel is 2, so step back to the finished level.
    await tester.tap(find.byTooltip('Level sebelumnya'));
    await tester.pump();

    expect(find.text('Lanjutkan Permainan (Stage 5)'), findsOneWidget);
    await tester.tap(find.text('Lanjutkan Permainan (Stage 5)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(GameScreen), findsOneWidget);
    expect(app.session?.stage, 5);
    expect(app.session?.elapsedSeconds, 12);
  });

  testWidgets('new game over the saved session asks for confirmation', (
    tester,
  ) async {
    final saved = fixtureSession(
      mode: GameMode.stage,
      level: 1,
      stage: 14,
      elapsedSeconds: 40,
    );
    final app = await testApp(
      progress: const Progress(
        monthlyPoints: 0,
        pointsMonth: '2026-12',
        completedByLevel: {1: 13},
      ),
      session: saved,
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: LevelsTab()),
        ),
      ),
    );
    expect(find.text('Lanjutkan Permainan (Stage 14)'), findsOneWidget);
    await tester.tap(find.text('Mulai Permainan Baru'));
    await tester.pumpAndSettle();

    expect(find.text('Ganti permainan tersimpan?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(find.byType(GameScreen), findsNothing);
    expect(app.session?.elapsedSeconds, 40);
    expect(find.text('Lanjutkan Permainan (Stage 14)'), findsOneWidget);
  });

  testWidgets('switching stages asks before replacing the saved game', (
    tester,
  ) async {
    final saved = fixtureSession(
      mode: GameMode.stage,
      level: 1,
      stage: 14,
      elapsedSeconds: 40,
    );
    final app = await testApp(
      progress: const Progress(
        monthlyPoints: 0,
        pointsMonth: '2026-12',
        completedByLevel: {1: 13},
      ),
      session: saved,
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: LevelsTab()),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('stage-2')));
    await tester.pumpAndSettle();
    expect(find.text('Ganti permainan tersimpan?'), findsOneWidget);

    await tester.tap(find.text('Ganti'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(app.session?.stage, 2);
    expect(find.byType(GameScreen), findsOneWidget);
  });

  testWidgets('long-pressing prev ten levels stops at level 1', (tester) async {
    final app = await testApp(
      progress: const Progress(
        monthlyPoints: 0,
        pointsMonth: '2026-12',
        completedByLevel: {1: 30, 2: 30, 3: 30, 4: 30},
      ),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: LevelsTab()),
        ),
      ),
    );
    expect(find.text('Level 5'), findsOneWidget);
    await tester.longPress(find.byTooltip('Level sebelumnya'));
    await tester.pump();
    expect(find.text('Level 1'), findsOneWidget);
  });

  testWidgets('completed stages are replayable', (tester) async {
    final app = await testApp(
      progress: const Progress(
        monthlyPoints: 0,
        pointsMonth: '2026-12',
        completedByLevel: {1: 30},
      ),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: LevelsTab()),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Level sebelumnya'));
    await tester.pump();
    expect(find.text('Main Ulang Level'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('stage-1')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(app.session?.stage, 1);
    expect(find.byType(GameScreen), findsOneWidget);
  });

  testWidgets('level 10000 shows the diamond tier and hides the next control', (
    tester,
  ) async {
    final app = await testApp(
      progress: Progress(
        monthlyPoints: 0,
        pointsMonth: '2026-12',
        completedByLevel: {for (var i = 1; i < kLevelCount; i++) i: 30},
      ),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: LevelsTab()),
        ),
      ),
    );
    expect(find.text('Level 10000'), findsOneWidget);
    expect(find.textContaining('Berlian'), findsOneWidget);
    expect(find.byTooltip('Level berikutnya'), findsNothing);
  });
}
