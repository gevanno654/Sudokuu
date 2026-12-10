import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/game_session.dart';
import '../../state/app_state.dart';
import '../../state/game_controller.dart';
import '../../widgets/loading_overlay.dart';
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
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    controller.addListener(_onControllerChanged);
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
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      controller.pause();
      _save();
    }
  }

  void _onControllerChanged() {
    if (_finished || controller.status == GameStatus.playing) return;
    _finished = true;
    _finish();
  }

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
      action = await showWinSheet(
        context,
        controller: controller,
        outcome: outcome,
        isStage: controller.mode == GameMode.stage,
        levelCompleted: outcome.levelCompleted,
      );
    } else {
      action = await showLoseSheet(context);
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
    } else {
      await _startFresh(
        () => _app.startStage(controller.level, controller.stage + 1),
      );
    }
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

  Future<void> _openPause() async {
    if (controller.status != GameStatus.playing) return;
    controller.pause();
    await _save();
    if (!mounted) return;
    await showPauseSheet(
      context,
      controller: controller,
      onExit: _backToShell,
    );
    if (!mounted || _finished) return;
    controller.resume();
  }

  Future<void> _openSettings() async {
    final wasPaused = controller.isPaused;
    controller.pause();
    await _save();
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
    if (!mounted) return;
    if (!wasPaused) controller.resume();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              return Column(
                children: [
                  GameTopBar(
                    onPause: _openPause,
                    onSettings: _openSettings,
                    monthlyPoints: _app.progress.monthlyPoints,
                  ),
                  const SizedBox(height: 12),
                  StatusStrip(controller: controller),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Center(
                      child: SudokuBoard(controller: controller),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ToolsRow(controller: controller),
                  const SizedBox(height: 12),
                  NumberPad(controller: controller),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Shows a blocking loading overlay while a puzzle is generated.
Future<T> withLoadingOverlay<T>(
  BuildContext context,
  Future<T> Function() work,
) async {
  unawaited(showLoadingOverlay(context));
  try {
    return await work();
  } finally {
    if (context.mounted) hideLoadingOverlay(context);
  }
}

