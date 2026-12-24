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

  static const placeAsset = 'sounds/place.wav';
  static const errorAsset = 'sounds/error.wav';
  static const winAsset = 'sounds/win.wav';
  static const loseAsset = 'sounds/lose.wav';

  final Settings Function() _settings;
  final AudioBackend _audio;
  final HapticBackend _haptics;

  @override
  void tap() {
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

  @override
  void lose() {
    _play(loseAsset);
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
///
/// Each effect gets a small pool of preloaded players. All players mix with
/// each other and with other apps instead of requesting audio focus, so one
/// effect can never interrupt another while it is still playing.
class AudioPlayersBackend implements AudioBackend {
  static final AudioContext _audioContext = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      options: const {AVAudioSessionOptions.mixWithOthers},
    ),
  );

  final Map<String, Future<AudioPool>> _pools = {};

  Future<AudioPool> _poolFor(String asset) {
    return _pools.putIfAbsent(
      asset,
      () => AudioPool.create(
        source: AssetSource(asset),
        audioContext: _audioContext,
        minPlayers: 2,
        maxPlayers: 3,
      ),
    );
  }

  @override
  Future<void> play(String asset) async {
    final future = _poolFor(asset);
    try {
      final pool = await future;
      await pool.start();
    } catch (_) {
      // Audio is optional; never let a playback failure interrupt the game.
      if (identical(_pools[asset], future)) _pools.remove(asset);
    }
  }

  @override
  Future<void> dispose() async {
    final pools = _pools.values.toList();
    _pools.clear();
    for (final pool in pools) {
      try {
        await (await pool).dispose();
      } catch (_) {
        // Ignore players that failed to initialize.
      }
    }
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
