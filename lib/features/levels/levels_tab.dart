import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_constants.dart';
import '../../core/formatters.dart';
import '../../data/models/game_session.dart';
import '../../state/app_state.dart';
import '../../widgets/app_icon_button.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/loading_overlay.dart';
import '../../widgets/motion.dart';
import '../../widgets/points_badge.dart';
import '../game/game_screen.dart';
import '../settings/settings_screen.dart';
import 'widgets/jump_level_dialog.dart';
import 'widgets/level_slider.dart';
import 'widgets/stage_grid.dart';

/// Campaign tab: pick a level, then a stage, and start playing.
class LevelsTab extends StatefulWidget {
  const LevelsTab({super.key});

  @override
  State<LevelsTab> createState() => _LevelsTabState();
}

class _LevelsTabState extends State<LevelsTab> {
  int? _level;

  AppState get _app => context.read<AppState>();

  int get _selectedLevel => _level ?? _app.progress.currentLevel;

  void _select(int level) {
    final next = level.clamp(1, kLevelCount);
    if (next == _level) return;
    setState(() => _level = next);
  }

  Future<void> _jump() async {
    final level = await showJumpLevelDialog(
      context,
      initialLevel: _selectedLevel,
    );
    if (level != null) _select(level);
  }

  bool _continuesSession(GameSession session, int stage) =>
      session.mode == GameMode.stage &&
      session.level == _selectedLevel &&
      session.stage == stage;

  /// Resumes the saved game when [stage] is the one in progress; otherwise the
  /// player is asked before the saved game is replaced.
  Future<void> _openStage(int stage) async {
    final existing = _app.session;
    if (existing != null && _continuesSession(existing, stage)) {
      await _resume(existing);
      return;
    }
    if (!await _confirmReplace() || !mounted) return;
    await _launchStage(stage);
  }

  /// Explicit "new game" action: always confirms while a game is saved.
  Future<void> _startNewGame(int stage) async {
    if (!await _confirmReplace() || !mounted) return;
    await _launchStage(stage);
  }

  Future<bool> _confirmReplace() async {
    if (_app.session == null) return true;
    return showConfirmDialog(
      context,
      title: 'Ganti permainan tersimpan?',
      message:
          'Permainan yang tersimpan akan diganti dengan stage baru. '
          'Progres permainan lama tidak bisa dikembalikan.',
      confirmLabel: 'Ganti',
    );
  }

  Future<void> _launchStage(int stage) async {
    final level = _selectedLevel;
    if (!_app.progress.isLevelUnlocked(level)) return;
    final session = await withLoadingOverlay(
      context,
      () => _app.startStage(level, stage),
    );
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => GameScreen(session: session)),
    );
  }

  Future<void> _resume(GameSession session) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => GameScreen(session: session)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final progress = app.progress;
    final level = _selectedLevel;
    final unlocked = progress.isLevelUnlocked(level);
    final active = progress.activeStage(level);
    final session = app.session;
    final continuingStage =
        session != null &&
            session.mode == GameMode.stage &&
            session.level == level
        ? session.stage
        : 0;
    final continuing = unlocked && continuingStage != 0;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            children: [
              _Header(monthlyPoints: progress.monthlyPoints),
              const SizedBox(height: 20),
              LevelSlider(
                level: level,
                currentLevel: progress.currentLevel,
                progress: progress,
                onPrev: () => _select(level - 1),
                onNext: () => _select(level + 1),
                onPrevTen: () => _select(level - 10),
                onNextTen: () => _select(level + 10),
                onJump: (_) => _jump(),
              ),
              const SizedBox(height: 20),
              StageGrid(
                level: level,
                progress: progress,
                onStageTap: _openStage,
              ),
            ],
          ),
        ),
        _Actions(
          continuing: continuing,
          unlocked: unlocked,
          levelComplete: progress.isLevelComplete(level),
          activeStage: continuingStage,
          onContinue: continuing ? () => _resume(session!) : null,
          onStart: () => _startNewGame(active == 0 ? 1 : active),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.monthlyPoints});

  final int monthlyPoints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const AppLogo(),
            const SizedBox(width: 8),
            Expanded(child: Text('Sudokuu', style: theme.textTheme.titleLarge)),
            AppIconButton(
              icon: Icons.settings,
              tooltip: 'Pengaturan',
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Level & Stage', style: theme.textTheme.headlineMedium),
                  Text(
                    'Kesulitan Acak • $kStagesPerLevel Stage per Level',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            PointsBadge(label: '${formatNumber(monthlyPoints)} Poin'),
          ],
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.continuing,
    required this.unlocked,
    required this.levelComplete,
    required this.activeStage,
    required this.onContinue,
    required this.onStart,
  });

  final bool continuing;
  final bool unlocked;
  final bool levelComplete;
  final int activeStage;
  final VoidCallback? onContinue;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final String primaryLabel;
    final VoidCallback? primaryAction;
    if (!unlocked) {
      primaryLabel = 'Selesaikan level sebelumnya';
      primaryAction = null;
    } else if (continuing) {
      primaryLabel = 'Lanjutkan Permainan (Stage $activeStage)';
      primaryAction = onContinue;
    } else if (levelComplete) {
      primaryLabel = 'Main Ulang Level';
      primaryAction = onStart;
    } else {
      primaryLabel = 'Mulai Permainan Baru';
      primaryAction = onStart;
    }

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ActionButton(
              label: primaryLabel,
              icon: continuing ? Icons.play_arrow : null,
              primary: true,
              onPressed: primaryAction,
            ),
            if (continuing) ...[
              const SizedBox(height: 8),
              _ActionButton(
                label: 'Mulai Permainan Baru',
                primary: false,
                onPressed: onStart,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.primary,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final bool primary;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final background = primary ? scheme.primary : scheme.secondaryContainer;
    final foreground = primary ? scheme.onPrimary : scheme.onSecondaryContainer;

    return PressableScale(
      enabled: onPressed != null,
      pressedScale: 0.98,
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: background,
            foregroundColor: foreground,
            disabledBackgroundColor: scheme.surfaceContainerHighest,
            disabledForegroundColor: scheme.onSurfaceVariant,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(kRadiusMd),
            ),
            textStyle: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                ],
                Text(label),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
