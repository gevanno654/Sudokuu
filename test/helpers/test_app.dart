import 'package:sudokuu/data/models/game_session.dart';
import 'package:sudokuu/data/models/progress.dart';
import 'package:sudokuu/data/models/settings.dart';
import 'package:sudokuu/data/storage/key_value_store.dart';
import 'package:sudokuu/data/storage/progress_repository.dart';
import 'package:sudokuu/data/storage/session_repository.dart';
import 'package:sudokuu/data/storage/settings_repository.dart';
import 'package:sudokuu/state/app_state.dart';

import 'fixtures.dart';

/// Builds an AppState over an in-memory store, pre-saving any fixture.
Future<AppState> testApp({
  Progress? progress,
  Settings? settings,
  GameSession? session,
}) async {
  final store = InMemoryStore();
  if (settings != null) await SettingsRepository(store).save(settings);
  if (progress != null) await ProgressRepository(store).save(progress);
  if (session != null) await SessionRepository(store).save(session);

  final app = AppState(
    settingsRepository: SettingsRepository(store),
    progressRepository: ProgressRepository(store),
    sessionRepository: SessionRepository(store),
    puzzleFactory: fakePuzzle,
    now: () => DateTime(2026, 12, 10),
  );
  await app.bootstrap();
  return app;
}