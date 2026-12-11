import '../../core/app_constants.dart';
import 'difficulty.dart';

/// Trophy earned by completing every stage of a level.
enum TrophyTier {
  bronze('Perunggu'),
  silver('Perak'),
  gold('Emas'),
  platinum('Platinum'),
  diamond('Berlian');

  const TrophyTier(this.label);

  final String label;

  static TrophyTier forLevel(int level) {
    if (level <= 10) return TrophyTier.bronze;
    if (level <= 100) return TrophyTier.silver;
    if (level <= 1000) return TrophyTier.gold;
    if (level <= 5000) return TrophyTier.platinum;
    return TrophyTier.diamond;
  }
}

/// Outcome of completing one campaign stage.
class StageCompletion {
  const StageCompletion({
    required this.pointsAwarded,
    required this.levelCompleted,
    required this.trophy,
    required this.progress,
  });

  final int pointsAwarded;
  final bool levelCompleted;
  final TrophyTier? trophy;
  final Progress progress;
}

/// Persistent campaign progress: monthly points and the highest stage
/// completed per level.
class Progress {
  const Progress({
    required this.monthlyPoints,
    required this.pointsMonth,
    required this.completedByLevel,
  });

  factory Progress.empty(DateTime now) => Progress(
    monthlyPoints: 0,
    pointsMonth: monthKey(now),
    completedByLevel: const {},
  );

  final int monthlyPoints;

  /// Month of [monthlyPoints] in `yyyy-MM` form.
  final String pointsMonth;

  /// Level number to the highest stage completed in it. A value of 30 means
  /// the level is complete.
  final Map<int, int> completedByLevel;

  static String monthKey(DateTime now) =>
      '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}';

  /// Returns this progress adjusted for the month containing [now].
  Progress withMonthlyReset(DateTime now) {
    final key = monthKey(now);
    if (pointsMonth == key) return this;
    return copyWith(monthlyPoints: 0, pointsMonth: key);
  }

  int completedStages(int level) => completedByLevel[level] ?? 0;

  bool isLevelComplete(int level) => completedStages(level) >= kStagesPerLevel;

  /// Level 1 is always open; every later level needs the previous one done.
  bool isLevelUnlocked(int level) {
    if (level <= 1) return true;
    if (level > kLevelCount) return false;
    return isLevelComplete(level - 1);
  }

  /// Stage that should be played next in [level], or 0 when the level is
  /// locked or already complete.
  int activeStage(int level) {
    if (!isLevelUnlocked(level)) return 0;
    final completed = completedStages(level);
    return completed >= kStagesPerLevel ? 0 : completed + 1;
  }

  int get trophyCount =>
      completedByLevel.values.where((stage) => stage >= kStagesPerLevel).length;

  /// First level that is not complete, capped at the last level.
  int get currentLevel {
    for (var level = 1; level <= kLevelCount; level++) {
      if (!isLevelComplete(level)) return level;
    }
    return kLevelCount;
  }

  StageCompletion completeStage({
    required int level,
    required int stage,
    required Difficulty difficulty,
    required DateTime now,
  }) {
    final reset = withMonthlyReset(now);
    final target = stage.clamp(1, kStagesPerLevel);
    final previous = reset.completedStages(level);
    final firstClear = target > previous;
    final highest = firstClear ? target : previous;
    final justCompletedLevel =
        !reset.isLevelComplete(level) && highest >= kStagesPerLevel;
    final awarded = firstClear ? difficulty.points : 0;
    final progress = reset.copyWith(
      monthlyPoints: reset.monthlyPoints + awarded,
      completedByLevel: {...reset.completedByLevel, level: highest},
    );
    return StageCompletion(
      pointsAwarded: awarded,
      levelCompleted: justCompletedLevel,
      trophy: justCompletedLevel ? TrophyTier.forLevel(level) : null,
      progress: progress,
    );
  }

  Progress addClassicPoints(Difficulty difficulty, DateTime now) {
    final reset = withMonthlyReset(now);
    return reset.copyWith(
      monthlyPoints: reset.monthlyPoints + difficulty.points,
    );
  }

  Progress copyWith({
    int? monthlyPoints,
    String? pointsMonth,
    Map<int, int>? completedByLevel,
  }) {
    return Progress(
      monthlyPoints: monthlyPoints ?? this.monthlyPoints,
      pointsMonth: pointsMonth ?? this.pointsMonth,
      completedByLevel: completedByLevel ?? this.completedByLevel,
    );
  }

  Map<String, dynamic> toJson() => {
    'monthlyPoints': monthlyPoints,
    'pointsMonth': pointsMonth,
    'completedByLevel': {
      for (final entry in completedByLevel.entries)
        entry.key.toString(): entry.value,
    },
  };

  factory Progress.fromJson(Map<String, dynamic> json) {
    final raw = json['completedByLevel'];
    final completed = <int, int>{};
    if (raw is Map) {
      for (final entry in raw.entries) {
        completed[int.parse(entry.key.toString())] = entry.value as int;
      }
    }
    return Progress(
      monthlyPoints: json['monthlyPoints'] as int? ?? 0,
      pointsMonth: json['pointsMonth'] as String? ?? '',
      completedByLevel: completed,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Progress ||
        other.monthlyPoints != monthlyPoints ||
        other.pointsMonth != pointsMonth ||
        other.completedByLevel.length != completedByLevel.length) {
      return false;
    }
    for (final entry in completedByLevel.entries) {
      if (other.completedByLevel[entry.key] != entry.value) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    monthlyPoints,
    pointsMonth,
    Object.hashAllUnordered(
      completedByLevel.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}
