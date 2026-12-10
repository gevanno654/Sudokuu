import 'package:flutter/foundation.dart';

import '../core/app_constants.dart';
import '../core/feedback_service.dart';
import '../data/models/difficulty.dart';
import '../data/models/game_outcome.dart';
import '../data/models/game_session.dart';
import '../data/models/progress.dart';
import '../data/models/settings.dart';
import '../data/storage/key_value_store.dart';
import '../data/storage/progress_repository.dart';
import '../data/storage/session_repository.dart';
import '../data/storage/settings_repository.dart';
import '../engine/difficulty_picker.dart';
import '../engine/puzzle_service.dart';
import '../services/audio_feedback.dart';

/// Owns persisted settings, campaign progress, and the resumable session.
class AppState extends ChangeNotifier {
  AppState({
    required SettingsRepository settingsRepository,
    required ProgressRepository progressRepository,
    required SessionRepository sessionRepository,
    PuzzleFactory? puzzleFactory,
    DateTime Function()? now,
    FeedbackService? feedback,
  })  : _settingsRepository = settingsRepository,
        _progressRepository = progressRepository,
        _sessionRepository = sessionRepository,
        _puzzleFactory = puzzleFactory ??
            ((difficulty, seed) => PuzzleService.generate(
                  difficulty: difficulty,
                  seed: seed,
                )),
        _now = now ?? DateTime.now,
        feedback = feedback ?? const NoopFeedbackService() {
    _progress = Progress.empty(_now());
  }

  static Future<AppState> create() async {
    final store = await SharedPrefsStore.create();
    late final AppState app;
    app = AppState(
      settingsRepository: SettingsRepository(store),
      progressRepository: ProgressRepository(store),
      sessionRepository: SessionRepository(store),
      feedback: AppFeedbackService(settings: () => app.settings),
    );
    await app.bootstrap();
    return app;
  }

  final SettingsRepository _settingsRepository;
  final ProgressRepository _progressRepository;
  final SessionRepository _sessionRepository;
  final PuzzleFactory _puzzleFactory;
  final DateTime Function() _now;

  final FeedbackService feedback;

  Settings _settings = const Settings();
  late Progress _progress;
  GameSession? _session;
  bool _ready = false;

  Settings get settings => _settings;
  Progress get progress => _progress;
  GameSession? get session => _session;
  bool get ready => _ready;
  DateTime get now => _now();

  Future<void> bootstrap() async {
    _settings = await _settingsRepository.load();
    _progress = await _progressRepository.load(now);
    _session = await _sessionRepository.load();
    _ready = true;
    notifyListeners();
  }

  Future<void> updateSettings(Settings settings) async {
    _settings = settings;
    await _settingsRepository.save(settings);
    notifyListeners();
  }

  Future<void> saveSession(GameSession session) async {
    _session = session;
    await _sessionRepository.save(session);
    notifyListeners();
  }

  Future<void> clearSession() async {
    _session = null;
    await _sessionRepository.clear();
    notifyListeners();
  }

  Future<GameSession> startClassic(Difficulty difficulty) {
    final seed = now.microsecondsSinceEpoch & 0x7fffffff;
    return _start(
      mode: GameMode.classic,
      difficulty: difficulty,
      seed: seed,
    );
  }

  Future<GameSession> startStage(int level, int stage) {
    return _start(
      mode: GameMode.stage,
      difficulty: DifficultyPicker.forStage(level, stage),
      seed: level * 1000 + stage,
      level: level,
      stage: stage,
    );
  }

  /// Replays a stage after a loss with a freshly randomized puzzle.
  ///
  /// [previous] supplies the level, stage, and difficulty.
  Future<GameSession> restartStage(GameSession previous) {
    final seed = (now.microsecondsSinceEpoch & 0x7fffffff) ^
        (previous.level * 1000 + previous.stage);
    return _start(
      mode: GameMode.stage,
      difficulty: previous.difficulty,
      seed: seed,
      level: previous.level,
      stage: previous.stage,
    );
  }

  Future<GameSession> _start({    required GameMode mode,
    required Difficulty difficulty,
    required int seed,
    int level = 0,
    int stage = 0,
  }) async {
    final puzzle = await _puzzleFactory(difficulty, seed);
    final session = GameSession(
      mode: mode,
      level: level,
      stage: stage,
      difficulty: difficulty,
      puzzle: List<int>.of(puzzle.givens),
      solution: List<int>.of(puzzle.solution),
      entries: List<int>.filled(81, 0),
      notes: List<int>.filled(81, 0),
      hintsLeft: kHintsPerGame,
      updatedAt: now,
    );
    await saveSession(session);
    return session;
  }

  Future<GameOutcome> finishSession(
    GameSession session, {
    required bool won,
  }) async {
    var outcome = const GameOutcome(
      pointsAwarded: 0,
      levelCompleted: false,
      trophy: null,
    );

    if (won) {
      if (session.mode == GameMode.stage) {
        final completion = _progress.completeStage(
          level: session.level,
          stage: session.stage,
          difficulty: session.difficulty,
          now: now,
        );
        _progress = completion.progress;
        outcome = GameOutcome(
          pointsAwarded: completion.pointsAwarded,
          levelCompleted: completion.levelCompleted,
          trophy: completion.trophy,
        );
      } else {
        _progress = _progress.addClassicPoints(session.difficulty, now);
        outcome = GameOutcome(
          pointsAwarded: session.difficulty.points,
          levelCompleted: false,
          trophy: null,
        );
      }
      await _progressRepository.save(_progress);
    }

    await clearSession();
    return outcome;
  }
}