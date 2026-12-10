import 'progress.dart';

/// What the player earned when a classic or stage game is won.
class GameOutcome {
  const GameOutcome({
    required this.pointsAwarded,
    required this.levelCompleted,
    required this.trophy,
  });

  final int pointsAwarded;
  final bool levelCompleted;
  final TrophyTier? trophy;
}