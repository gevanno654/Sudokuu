import 'package:flutter/material.dart';

import '../../../core/app_constants.dart';
import '../../../core/formatters.dart';
import '../../../data/models/game_session.dart';
import '../../../widgets/app_buttons.dart';

/// Resumable game card, or an empty state with a new-game action.
class SavedSessionCard extends StatelessWidget {
  const SavedSessionCard({
    super.key,
    required this.session,
    required this.onContinue,
    required this.onNewGame,
  });

  final GameSession? session;
  final VoidCallback onContinue;
  final VoidCallback onNewGame;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final saved = session;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(kRadiusLg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      saved == null
                          ? 'Mode Klasik'
                          : saved.mode == GameMode.stage
                              ? 'Level ${saved.level} • Stage ${saved.stage}'
                              : 'Mode Klasik',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    Text(
                      saved == null
                          ? 'Belum Ada Permainan'
                          : 'Permainan Tersimpan',
                      style: theme.textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(kRadiusMd),
                ),
                child: Icon(
                  saved == null ? Icons.add : Icons.grid_on,
                  color: scheme.onSecondaryContainer,
                ),
              ),
            ],
          ),
          if (saved != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Kesulitan: ${saved.difficulty.label}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  formatDuration(saved.elapsedSeconds),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontFamily: 'SourceCodePro',
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          if (saved != null) ...[
            PrimaryButton(
              label: 'Lanjutkan Permainan',
              icon: Icons.play_arrow,
              onPressed: onContinue,
            ),
            const SizedBox(height: 8),
          ],
          SecondaryButton(label: 'Permainan Baru', onPressed: onNewGame),
        ],
      ),
    );
  }
}
