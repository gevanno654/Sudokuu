import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/game_session.dart';
import '../../state/app_state.dart';
import '../../state/game_controller.dart';
import '../../widgets/loading_overlay.dart';
import '../settings/settings_screen.dart';
import 'widgets/game_top_bar.dart';
import 'widgets/number_pad.dart';
import 'widgets/status_strip.dart';
import 'widgets/sudoku_board.dart';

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    controller.addListener(_persistIfNeeded);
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
    controller.removeListener(_persistIfNeeded);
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

  void _persistIfNeeded() {
    if (controller.status != GameStatus.playing) {
      _save();
    }
  }

  Future<void> _save() async {
    await _app.saveSession(controller.toSession());
  }

  Future<void> _openSettings() async {
    final wasPaused = controller.isPaused;
    controller.pause();
    _save();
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
                    onPause: controller.pause,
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