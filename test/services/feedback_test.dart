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
  test('respects sound and haptic toggles', () async {
    final audio = FakeAudio();
    final haptics = FakeHaptics();
    var settings = const Settings(sound: true, haptics: true);
    final service = AppFeedbackService(
      settings: () => settings,
      audio: audio,
      haptics: haptics,
    );

    service.tap();
    service.place();
    service.error();
    service.win();
    await Future<void>.delayed(Duration.zero);

    expect(audio.played, [
      'sounds/tap.wav',
      'sounds/place.wav',
      'sounds/error.wav',
      'sounds/win.wav',
    ]);
    expect(haptics.lightCount, 2);
    expect(haptics.mediumCount, 1);
    expect(haptics.heavyCount, 1);

    settings = const Settings(sound: false, haptics: false);
    audio.played.clear();
    haptics.lightCount = 0;
    haptics.mediumCount = 0;
    haptics.heavyCount = 0;
    service.tap();
    service.error();
    await Future<void>.delayed(Duration.zero);
    expect(audio.played, isEmpty);
    expect(
      haptics.lightCount + haptics.mediumCount + haptics.heavyCount,
      0,
    );
  });

  test('sound assets exist', () {
    for (final name in ['tap', 'place', 'error', 'win']) {
      final file = File('assets/sounds/$name.wav');
      expect(file.existsSync(), isTrue, reason: '$name.wav is missing');
      expect(file.lengthSync(), greaterThan(44));
    }
  });
}
