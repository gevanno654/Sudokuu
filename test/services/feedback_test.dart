import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/data/models/settings.dart';
import 'package:sudokuu/services/audio_feedback.dart';

class FakeAudio implements AudioBackend {
  final played = <String>[];

  @override
  Future<void> play(String asset) async => played.add(asset);

  @override
  Future<void> dispose() async {}
}

class FakeHaptics implements HapticBackend {
  int lightCount = 0;
  int mediumCount = 0;
  int heavyCount = 0;

  @override
  Future<void> light() async => lightCount++;

  @override
  Future<void> medium() async => mediumCount++;

  @override
  Future<void> heavy() async => heavyCount++;
}

void main() {
  test('tap only vibrates and never plays a sound', () async {
    final audio = FakeAudio();
    final haptics = FakeHaptics();
    final service = AppFeedbackService(
      settings: () => const Settings(),
      audio: audio,
      haptics: haptics,
    );
    service.tap();
    await Future<void>.delayed(Duration.zero);
    expect(audio.played, isEmpty);
    expect(haptics.lightCount, 1);
  });

  test('place, error, win, and lose still play their sounds', () async {
    final audio = FakeAudio();
    final haptics = FakeHaptics();
    final service = AppFeedbackService(
      settings: () => const Settings(),
      audio: audio,
      haptics: haptics,
    );
    service.place();
    service.error();
    service.win();
    service.lose();
    await Future<void>.delayed(Duration.zero);
    expect(audio.played, [
      'sounds/place.wav',
      'sounds/error.wav',
      'sounds/win.wav',
      'sounds/lose.wav',
    ]);
    expect(haptics.lightCount, 1);
    expect(haptics.mediumCount, 1);
    expect(haptics.heavyCount, 1);
  });

  test('respects sound and haptic toggles', () async {
    final audio = FakeAudio();
    final haptics = FakeHaptics();
    final service = AppFeedbackService(
      settings: () => const Settings(sound: false, haptics: false),
      audio: audio,
      haptics: haptics,
    );

    service.tap();
    service.place();
    service.error();
    service.win();
    service.lose();
    await Future<void>.delayed(Duration.zero);

    expect(audio.played, isEmpty);
    expect(
      haptics.lightCount + haptics.mediumCount + haptics.heavyCount,
      0,
    );
  });

  test('place, error, win, and lose assets exist while tap does not', () {
    for (final name in ['place', 'error', 'win', 'lose']) {
      final file = File('assets/sounds/$name.wav');
      expect(file.existsSync(), isTrue, reason: '$name.wav is missing');
      expect(file.lengthSync(), greaterThan(44));
    }
    expect(File('assets/sounds/tap.wav').existsSync(), isFalse);
  });
}
