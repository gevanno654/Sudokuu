import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_constants.dart';
import '../../data/models/game_session.dart';
import '../../state/app_state.dart';
import '../../state/game_controller.dart';
import '../../widgets/loading_overlay.dart';
import '../../widgets/motion.dart';
import '../settings/settings_screen.dart';
import 'widgets/game_finish_action.dart';
import 'widgets/game_top_bar.dart';
import 'widgets/number_pad.dart';
import 'widgets/pause_sheet.dart';
import 'widgets/status_strip.dart';
import 'widgets/sudoku_board.dart';
import 'widgets/tools_row.dart';
import 'widgets/win_sheet.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.session});

  final GameSession session;

  @override
  State<GameScreen> createState() => GameScreenState();
}

class GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late final AppState _app = context.read<AppState>();
  late final GameController controller = GameController(
    session: widget.session,
    settings: _app.settings,
    feedback: _app.feedback,
  );
  late final Timer _timer;
  int _ticksSinceSave = 0;
  int? _savedSignature;
  bool _pausedInBackground = false;
  bool _finished = false;
  bool _pauseDialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _app.addListener(_applySettings);
    controller.addListener(_onControllerChanged);
    _savedSignature = _signature();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      controller.tick();
      _ticksSinceSave++;
      if (_ticksSinceSave >= 5) {
        _ticksSinceSave = 0;
        _save();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    controller.removeListener(_onControllerChanged);
    _app.removeListener(_applySettings);
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      if (controller.status == GameStatus.playing && !controller.isPaused) {
        _pausedInBackground = true;
        controller.pause();
        _save();
      }
      return;
    }
    if (state == AppLifecycleState.resumed && _pausedInBackground) {
      _pausedInBackground = false;
      controller.resume();
    }
  }

  /// Keeps the running game in sync with preferences changed from Settings.
  void _applySettings() {
    if (_finished) return;
    controller.applySettings(_app.settings);
  }

  void _onControllerChanged() {
    if (_finished) return;
    if (controller.status != GameStatus.playing) {
      _finished = true;
      setState(() {});
      _finish();
      return;
    }
    // Save as soon as the board changes; the timer is persisted separately
    // every few ticks so a crash never loses more than a couple of seconds.
    final signature = _signature();
    if (signature == _savedSignature) return;
    _savedSignature = signature;
    _save();
  }

  int _signature() => Object.hash(
    Object.hashAll(controller.entries),
    Object.hashAll(controller.notes),
    controller.mistakes,
    controller.hintsLeft,
    controller.notesMode,
  );

  Future<void> _save() async {
    if (_finished) return;
    await _app.saveSession(controller.toSession());
  }

  Future<void> _finish() async {
    final won = controller.status == GameStatus.won;
    final outcome = await _app.finishSession(controller.toSession(), won: won);
    if (!mounted) return;

    final GameFinishAction? action;
    if (won) {
      // Let the completed-board flash play before covering it with the sheet.
      await Future<void>.delayed(kWinSheetDelay);
      if (!mounted) return;
      action = await showWinSheet(
        context,
        controller: controller,
        outcome: outcome,
        isStage: controller.mode == GameMode.stage,
      );
    } else {
      action = await showLoseSheet(context, controller: controller);
    }
    if (!mounted) return;

    switch (action) {
      case GameFinishAction.next:
        await _startNext();
      case GameFinishAction.retry:
        await _retry();
      case GameFinishAction.back:
      case null:
        _backToShell();
    }
  }

  /// Classic: same difficulty, fresh puzzle. Stage: the next stage in order.
  Future<void> _startNext() async {
    if (controller.mode == GameMode.classic) {
      await _startFresh(() => _app.startClassic(controller.difficulty));
      return;
    }
    if (controller.stage >= kStagesPerLevel) {
      _backToShell();
      return;
    }
    await _startFresh(
      () => _app.startStage(controller.level, controller.stage + 1),
    );
  }

  /// After a loss: a brand-new stage with a new random seed, or a fresh
  /// classic puzzle at the same difficulty.
  Future<void> _retry() async {
    if (controller.mode == GameMode.classic) {
      await _startFresh(() => _app.startClassic(controller.difficulty));
      return;
    }
    final finished = controller.toSession();
    await _startFresh(() => _app.restartStage(finished));
  }

  Future<void> _startFresh(Future<GameSession> Function() start) async {
    final session = await withLoadingOverlay(context, start);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => GameScreen(session: session)),
    );
  }

  void _backToShell() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _handleSystemBack() {
    if (_finished) return;
    // Wait for the Android back event to finish before presenting the pause
    // dialog so its entrance transition is not swallowed by the back gesture.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _openPause();
    });
  }

  Future<void> _openPause() async {
    if (_pauseDialogOpen || controller.status != GameStatus.playing) return;
    _pauseDialogOpen = true;
    controller.pause();
    await _save();
    if (!mounted) return;
    await showPauseSheet(context, controller: controller, onExit: _backToShell);
    _pauseDialogOpen = false;
    if (!mounted || _finished) return;
    controller.resume();
  }

  Future<void> _openSettings() async {
    final wasPaused = controller.isPaused;
    controller.pause();
    await _save();
    if (!mounted) return;
    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const SettingsScreen()));
    if (!mounted) return;
    _applySettings();
    if (!wasPaused) controller.resume();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _finished,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || _finished) return;
        _handleSystemBack();
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                FadeSlideIn(
                  child: GameTopBar(
                    onPause: _openPause,
                    onSettings: _openSettings,
                    monthlyPoints: _app.progress.monthlyPoints,
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 30),
                  child: AnimatedBuilder(
                    animation: controller,
                    builder: (context, _) =>
                        StatusStrip(controller: controller),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: FadeSlideIn(
                    delay: const Duration(milliseconds: 60),
                    slide: 10,
                    child: Center(child: SudokuBoard(controller: controller)),
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 90),
                  child: ToolsRow(controller: controller),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 120),
                  child: NumberPad(controller: controller),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
