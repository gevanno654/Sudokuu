import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../core/feedback_service.dart';
import '../data/models/settings.dart';

/// Plays one short asset at a time.
abstract class AudioBackend {
  Future<void> play(String asset);
  Future<void> dispose();
}

/// Fires the platform's haptic motors.
abstract class HapticBackend {
  Future<void> light();
  Future<void> medium();
  Future<void> heavy();
}

/// [FeedbackService] that honours the sound and haptics settings.
///
/// Every call is fire-and-forget: game input must never wait on audio.
class AppFeedbackService extends FeedbackService {
  AppFeedbackService({
    required Settings Function() settings,
    AudioBackend? audio,
    HapticBackend? haptics,
  })  : _settings = settings,
        _audio = audio ?? AudioPlayersBackend(),
        _haptics = haptics ?? const SystemHapticBackend();

  static const tapAsset = 'sounds/tap.wav';
  static const placeAsset = 'sounds/place.wav';
  static const errorAsset = 'sounds/error.wav';
  static const winAsset = 'sounds/win.wav';

  final Settings Function() _settings;
  final AudioBackend _audio;
  final HapticBackend _haptics;

  @override
  void tap() {
    _play(tapAsset);
    _vibrate(_haptics.light);
  }

  @override
  void place() {
    _play(placeAsset);
    _vibrate(_haptics.light);
  }

  @override
  void error() {
    _play(errorAsset);
    _vibrate(_haptics.medium);
  }

  @override
  void win() {
    _play(winAsset);
    _vibrate(_haptics.heavy);
  }

  void _play(String asset) {
    if (!_settings().sound) return;
    unawaited(_audio.play(asset));
  }

  void _vibrate(Future<void> Function() haptic) {
    if (!_settings().haptics) return;
    unawaited(haptic());
  }
}

/// Plays assets through the `audioplayers` plugin.
class AudioPlayersBackend implements AudioBackend {
  final List<AudioPlayer> _players = [];
  int _next = 0;

  @override
  Future<void> play(String asset) async {
    if (_players.length < 3) {
      _players.add(AudioPlayer()..setReleaseMode(ReleaseMode.stop));
    }
    final player = _players[_next];
    _next = (_next + 1) % _players.length;
    await player.play(AssetSource(asset));
  }

  @override
  Future<void> dispose() async {
    for (final player in _players) {
      await player.dispose();
    }
    _players.clear();
  }
}

/// Uses the platform haptic feedback channels.
class SystemHapticBackend implements HapticBackend {
  const SystemHapticBackend();

  @override
  Future<void> light() => HapticFeedback.selectionClick();

  @override
  Future<void> medium() => HapticFeedback.lightImpact();

  @override
  Future<void> heavy() => HapticFeedback.mediumImpact();
}
