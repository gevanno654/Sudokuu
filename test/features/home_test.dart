import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sudokuu/core/app_theme.dart';
import 'package:sudokuu/data/models/difficulty.dart';
import 'package:sudokuu/data/models/progress.dart';
import 'package:sudokuu/features/game/game_screen.dart';
import 'package:sudokuu/features/home/difficulty_sheet.dart';
import 'package:sudokuu/features/home/home_tab.dart';

import '../helpers/fixtures.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('home shows points, trophies, and empty saved-game state',
      (tester) async {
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
          home: Scaffold(body: HomeTab(onOpenLevels: () {})),
        ),
      ),
    );
    expect(find.text('1.450'), findsOneWidget);
    expect(find.text('0 Piala'), findsOneWidget);
    expect(find.text('Desember 2026'), findsOneWidget);
    expect(find.text('Belum Ada Permainan'), findsOneWidget);
  });

  testWidgets('new game asks before overwriting a saved session',
      (tester) async {
    final app = await testApp(session: fixtureSession(elapsedSeconds: 42));
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: HomeTab(onOpenLevels: () {})),
        ),
      ),
    );
    await tester.tap(find.text('Permainan Baru'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sedang'));
    await tester.pumpAndSettle();
    expect(find.text('Ganti permainan tersimpan?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(app.session, isNotNull);
  });

  testWidgets('saved session card resumes the stored game', (tester) async {
    final app = await testApp(session: fixtureSession(elapsedSeconds: 42));
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: HomeTab(onOpenLevels: () {})),
        ),
      ),
    );
    expect(find.text('00:42'), findsOneWidget);
    expect(find.text('Kesulitan: Sedang'), findsOneWidget);
    await tester.tap(find.text('Lanjutkan Permainan'));
    await tester.pumpAndSettle();
    expect(find.byType(GameScreen), findsOneWidget);
  });

  testWidgets('new game sheet lists four difficulties and returns the tapped '
      'one', (tester) async {
    Difficulty? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                picked = await showDifficultySheet(context);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Mudah'), findsOneWidget);
    expect(find.text('Ahli'), findsOneWidget);
    await tester.tap(find.text('Sedang'));
    await tester.pumpAndSettle();
    expect(picked, Difficulty.medium);
  });
}
