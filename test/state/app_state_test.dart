import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/data/models/difficulty.dart';
import 'package:sudokuu/data/models/game_session.dart';
import 'package:sudokuu/data/storage/key_value_store.dart';
import 'package:sudokuu/data/storage/progress_repository.dart';
import 'package:sudokuu/data/storage/session_repository.dart';
import 'package:sudokuu/data/storage/settings_repository.dart';
import 'package:sudokuu/engine/difficulty_picker.dart';
import 'package:sudokuu/state/app_state.dart';

import '../helpers/fixtures.dart';

void main() {
  test('bootstrap loads persisted state and starts a classic session',
      () async {
    final app = AppState(
      settingsRepository: SettingsRepository(InMemoryStore()),
      progressRepository: ProgressRepository(InMemoryStore()),
      sessionRepository: SessionRepository(InMemoryStore()),
      puzzleFactory: fakePuzzle,
      now: () => DateTime(2026, 12, 10),
    );
    await app.bootstrap();
    expect(app.ready, isTrue);
    final session = await app.startClassic(Difficulty.medium);
    expect(session.mode, GameMode.classic);
    expect(app.session, session);
  });

  test('finishing a stage awards points once and clears the session', () async {
    final store = InMemoryStore();
    final app = AppState(
      settingsRepository: SettingsRepository(store),
      progressRepository: ProgressRepository(store),
      sessionRepository: SessionRepository(store),
      puzzleFactory: fakePuzzle,
      now: () => DateTime(2026, 12, 10),
    );
    await app.bootstrap();
    final session = await app.startStage(1, 1);
    final outcome = await app.finishSession(session, won: true);
    expect(outcome.pointsAwarded, greaterThan(0));
    expect(app.progress.completedStages(1), 1);
    expect(app.session, isNull);
  });

  test('losing clears the session without points', () async {
    final app = AppState(
      settingsRepository: SettingsRepository(InMemoryStore()),
      progressRepository: ProgressRepository(InMemoryStore()),
      sessionRepository: SessionRepository(InMemoryStore()),
      puzzleFactory: fakePuzzle,
      now: () => DateTime(2026, 12, 10),
    );
    await app.bootstrap();
    final session = await app.startClassic(Difficulty.hard);
    final outcome = await app.finishSession(session, won: false);
    expect(outcome.pointsAwarded, 0);
    expect(app.session, isNull);
    expect(app.progress.monthlyPoints, 0);
  });

  test('stage difficulty comes from the picker and session survives reload',
      () async {
    final store = InMemoryStore();
    final app = AppState(
      settingsRepository: SettingsRepository(store),
      progressRepository: ProgressRepository(store),
      sessionRepository: SessionRepository(store),
      puzzleFactory: fakePuzzle,
      now: () => DateTime(2026, 12, 10),
    );
    await app.bootstrap();
    final session = await app.startStage(5, 7);
    expect(session.difficulty, DifficultyPicker.forStage(5, 7));
    final reloaded = AppState(
      settingsRepository: SettingsRepository(store),
      progressRepository: ProgressRepository(store),
      sessionRepository: SessionRepository(store),
      puzzleFactory: fakePuzzle,
      now: () => DateTime(2026, 12, 10),
    );
    await reloaded.bootstrap();
    expect(reloaded.session, session);
  });
}