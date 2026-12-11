import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_constants.dart';
import '../../core/formatters.dart';
import '../../data/models/game_session.dart';
import '../../data/models/progress.dart';
import '../../state/app_state.dart';
import '../../widgets/app_icon_button.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/loading_overlay.dart';
import '../game/game_screen.dart';
import '../settings/settings_screen.dart';
import 'difficulty_sheet.dart';
import 'widgets/points_card.dart';
import 'widgets/saved_session_card.dart';
import 'widgets/trophy_level_card.dart';

/// Home dashboard: monthly points, saved game, and level trophies.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.onOpenLevels});

  final VoidCallback onOpenLevels;

  Future<void> _newGame(BuildContext context) async {
    final app = context.read<AppState>();
    final difficulty = await showDifficultySheet(context);
    if (difficulty == null || !context.mounted) return;

    if (app.session != null) {
      final confirmed = await showConfirmDialog(
        context,
        title: 'Ganti permainan tersimpan?',
        message:
            'Permainan yang tersimpan akan diganti dengan permainan baru. '
            'Progres permainan lama tidak bisa dikembalikan.',
        confirmLabel: 'Ganti',
      );
      if (!confirmed || !context.mounted) return;
    }

    final session = await withLoadingOverlay(
      context,
      () => app.startClassic(difficulty),
    );
    if (!context.mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => GameScreen(session: session)),
    );
  }

  Future<void> _resume(BuildContext context, GameSession session) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => GameScreen(session: session)),
    );
  }

  /// The stored month owns the points, so it also owns the label.
  String _monthLabel(Progress progress, AppState app) {
    final stored = monthLabelFromKey(progress.pointsMonth);
    return stored.isEmpty ? monthLabel(app.now) : stored;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final progress = app.progress;
    final theme = Theme.of(context);
    final firstLevel = progress.currentLevel;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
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
        PointsCard(
          monthlyPoints: progress.monthlyPoints,
          trophyCount: progress.trophyCount,
          month: _monthLabel(progress, app),
        ),
        const SizedBox(height: 16),
        SavedSessionCard(
          session: app.session,
          onContinue: () => _resume(context, app.session!),
          onNewGame: () => _newGame(context),
        ),
        const SizedBox(height: 24),
        Text('Koleksi Piala Level', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        Row(
          children: [
            for (var offset = 0; offset < 3; offset++) ...[
              if (offset > 0) const SizedBox(width: 8),
              Expanded(
                child: TrophyLevelCard(
                  level: (firstLevel + offset).clamp(1, kLevelCount),
                  progress: progress,
                  onTap: onOpenLevels,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
