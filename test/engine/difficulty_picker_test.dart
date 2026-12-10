import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/data/models/difficulty.dart';
import 'package:sudokuu/engine/difficulty_picker.dart';

void main() {
  test('never returns easy and favours hard/expert', () {
    final counts = <Difficulty, int>{};
    for (var level = 1; level <= 200; level++) {
      for (var stage = 1; stage <= 30; stage++) {
        final d = DifficultyPicker.forStage(level, stage);
        counts[d] = (counts[d] ?? 0) + 1;
      }
    }
    final total = counts.values.fold<int>(0, (a, b) => a + b);
    expect(counts[Difficulty.easy], isNull);
    expect(
      (counts[Difficulty.medium]! / total * 100).round(),
      inInclusiveRange(17, 23),
    );
    expect(
      (counts[Difficulty.hard]! / total * 100).round(),
      inInclusiveRange(37, 43),
    );
    expect(
      (counts[Difficulty.expert]! / total * 100).round(),
      inInclusiveRange(37, 43),
    );
  });

  test('stage difficulty is deterministic', () {
    expect(DifficultyPicker.forStage(7, 14), DifficultyPicker.forStage(7, 14));
  });
}