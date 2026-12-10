import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sudokuu/data/models/difficulty.dart';
import 'package:sudokuu/data/models/game_session.dart';
import 'package:sudokuu/data/models/progress.dart';
import 'package:sudokuu/data/models/settings.dart';
import 'package:sudokuu/data/storage/key_value_store.dart';
import 'package:sudokuu/data/storage/progress_repository.dart';
import 'package:sudokuu/data/storage/session_repository.dart';
import 'package:sudokuu/data/storage/settings_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('settings default when empty and persist when saved', () async {
    final store = InMemoryStore();
    final repo = SettingsRepository(store);
    expect(await repo.load(), const Settings());
    await repo.save(const Settings(sound: false, darkMode: true));
    expect((await repo.load()).sound, isFalse);
    expect((await repo.load()).darkMode, isTrue);
  });

  test('progress resets points on a new month when loaded', () async {
    final store = InMemoryStore();
    final repo = ProgressRepository(store);
    await repo.save(
      const Progress(
        monthlyPoints: 1450,
        pointsMonth: '2026-12',
        completedByLevel: {1: 13},
      ),
    );
    final loaded = await repo.load(DateTime(2027, 1, 2));
    expect(loaded.monthlyPoints, 0);
    expect(loaded.pointsMonth, '2027-01');
    expect(loaded.completedStages(1), 13);
  });

  test('session saves, loads, and clears', () async {
    final store = InMemoryStore();
    final repo = SessionRepository(store);
    expect(await repo.load(), isNull);
    final session = GameSession(
      mode: GameMode.classic,
      difficulty: Difficulty.medium,
      puzzle: List<int>.filled(81, 0),
      solution: List<int>.filled(81, 1),
      entries: List<int>.filled(81, 0),
      notes: List<int>.filled(81, 0),
      updatedAt: DateTime(2026, 12, 10),
    );
    await repo.save(session);
    expect(await repo.load(), session);
    await repo.clear();
    expect(await repo.load(), isNull);
  });

  test('SharedPrefsStore writes through shared_preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await SharedPrefsStore.create();
    await store.setString('x', 'y');
    expect(store.getString('x'), 'y');
    await store.remove('x');
    expect(store.getString('x'), isNull);
  });
}