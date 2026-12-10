import 'dart:math';

import '../data/models/difficulty.dart';

/// Deterministic per-stage difficulty selection.
///
/// Stages never use [Difficulty.easy]; medium is 20% and hard/expert are 40%
/// each. Because the roll only depends on `(level, stage)`, the same stage
/// always opens with the same difficulty.
class DifficultyPicker {
  static Difficulty forStage(int level, int stage) {
    final roll = Random(level * 1000 + stage).nextInt(100);
    if (roll < 20) return Difficulty.medium;
    if (roll < 60) return Difficulty.hard;
    return Difficulty.expert;
  }
}