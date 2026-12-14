import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/data/models/difficulty.dart';
import 'package:sudokuu/data/models/game_session.dart';
import 'package:sudokuu/data/models/progress.dart';
import 'package:sudokuu/data/models/settings.dart';

void main() {
  test('difficulty tables match the spec', () {
    expect(Difficulty.medium.givensTarget, 32);
    expect(Difficulty.hard.givensTarget, 27);
    expect(Difficulty.expert.givensTarget, 23);
    expect(Difficulty.easy.points, 50);
    expect(Difficulty.expert.points, 300);
    expect(Difficulty.medium.inStagePool, isTrue);
    expect(Difficulty.easy.inStagePool, isFalse);
    expect(
      Difficulty.medium.stageWeight +
          Difficulty.hard.stageWeight +
          Difficulty.expert.stageWeight,
      100,
    );
  });

  test('trophy tiers use the agreed level ranges', () {
    expect(TrophyTier.forLevel(1), TrophyTier.bronze);
    expect(TrophyTier.forLevel(10), TrophyTier.bronze);
    expect(TrophyTier.forLevel(11), TrophyTier.silver);
    expect(TrophyTier.forLevel(100), TrophyTier.silver);
    expect(TrophyTier.forLevel(101), TrophyTier.gold);
    expect(TrophyTier.forLevel(1000), TrophyTier.gold);
    expect(TrophyTier.forLevel(1001), TrophyTier.platinum);
    expect(TrophyTier.forLevel(5000), TrophyTier.platinum);
    expect(TrophyTier.forLevel(5001), TrophyTier.diamond);
    expect(TrophyTier.forLevel(10000), TrophyTier.diamond);
  });

  test(
    'first stage completion awards points once and unlocks the next stage',
    () {
      final p = Progress.empty(DateTime(2026, 12, 10));
      final first = p.completeStage(
        level: 1,
        stage: 1,
        difficulty: Difficulty.hard,
        now: DateTime(2026, 12, 10),
      );
      expect(first.pointsAwarded, 180);
      expect(first.progress.monthlyPoints, 180);
      expect(first.progress.completedStages(1), 1);
      expect(first.progress.isLevelUnlocked(2), isFalse);
      final replay = first.progress.completeStage(
        level: 1,
        stage: 1,
        difficulty: Difficulty.hard,
        now: DateTime(2026, 12, 10),
      );
      expect(replay.pointsAwarded, 0);
      expect(replay.progress.monthlyPoints, 180);
    },
  );

  test('completing stage 30 awards the level trophy and unlocks level 2', () {
    var p = Progress.empty(DateTime(2026, 12, 10));
    for (var s = 1; s <= 29; s++) {
      p = p
          .completeStage(
            level: 1,
            stage: s,
            difficulty: Difficulty.medium,
            now: DateTime(2026, 12, 10),
          )
          .progress;
    }
    final last = p.completeStage(
      level: 1,
      stage: 30,
      difficulty: Difficulty.medium,
      now: DateTime(2026, 12, 10),
    );
    expect(last.levelCompleted, isTrue);
    expect(last.trophy, TrophyTier.bronze);
    expect(last.progress.trophyCount, 1);
    expect(last.progress.isLevelUnlocked(2), isTrue);
    expect(last.progress.currentLevel, 2);
  });

  test('monthly points reset on a new month', () {
    const p = Progress(
      monthlyPoints: 1450,
      pointsMonth: '2026-12',
      completedByLevel: {},
    );
    final reset = p.withMonthlyReset(DateTime(2027, 1, 1));
    expect(reset.monthlyPoints, 0);
    expect(reset.pointsMonth, '2027-01');
  });

  test('completing past stage 30 clamps to the last stage', () {
    final now = DateTime(2026, 12, 10);
    final last = Progress.empty(now).completeStage(
      level: 1,
      stage: 31,
      difficulty: Difficulty.medium,
      now: now,
    );
    expect(last.progress.completedStages(1), 30);
    expect(last.levelCompleted, isTrue);

    var done = Progress.empty(now);
    for (var s = 1; s <= 30; s++) {
      done = done
          .completeStage(
            level: 1,
            stage: s,
            difficulty: Difficulty.medium,
            now: now,
          )
          .progress;
    }
    final extra = done.completeStage(
      level: 1,
      stage: 31,
      difficulty: Difficulty.expert,
      now: now,
    );
    expect(extra.pointsAwarded, 0);
    expect(extra.levelCompleted, isFalse);
    expect(extra.trophy, isNull);
    expect(extra.progress.completedStages(1), 30);
  });

  test('activeStage points at the next stage, or 0 when unavailable', () {
    final now = DateTime(2026, 12, 10);
    expect(Progress.empty(now).activeStage(1), 1);
    expect(Progress.empty(now).activeStage(2), 0, reason: 'level is locked');
    const midway = Progress(
      monthlyPoints: 0,
      pointsMonth: '2026-12',
      completedByLevel: {1: 13, 2: 30},
    );
    expect(midway.activeStage(1), 14);
    expect(midway.activeStage(2), 0, reason: 'level is complete');
    expect(midway.activeStage(3), 1);
  });

  test('settings and session JSON round-trip', () {
    const settings = Settings(sound: false, darkMode: true);
    expect(Settings.fromJson(settings.toJson()), settings);
    final session = GameSession(
      mode: GameMode.stage,
      level: 3,
      stage: 12,
      difficulty: Difficulty.expert,
      puzzle: List<int>.filled(81, 0),
      solution: List<int>.filled(81, 1),
      entries: List<int>.filled(81, 0),
      notes: List<int>.filled(81, 0),
      elapsedSeconds: 402,
      mistakes: 1,
      hintsLeft: 2,
      updatedAt: DateTime(2026, 12, 10),
    );
    expect(GameSession.fromJson(session.toJson()), session);
  });

  test('legacy autoClearNotes key is ignored and settings still round-trip', () {
    final legacy = Settings.fromJson({'sound': false, 'autoClearNotes': false});
    expect(legacy, const Settings(sound: false));
    final json = legacy.toJson();
    expect(json.containsKey('autoClearNotes'), isFalse);
  });
}
