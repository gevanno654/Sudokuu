import 'package:flutter/material.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_constants.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../data/models/game_outcome.dart';
import '../../../data/models/game_session.dart';
import '../../../data/models/progress.dart' show TrophyTier;
import '../../../state/game_controller.dart';
import '../../../widgets/app_buttons.dart';
import '../../../widgets/motion.dart';
import 'game_finish_action.dart';

/// The label on the primary button of the win sheet.
String winPrimaryLabel(GameController controller) {
  if (controller.mode == GameMode.classic) return 'Main Lagi';
  if (controller.stage >= kStagesPerLevel) {
    return controller.level >= kLevelCount
        ? 'Semua Level Selesai'
        : 'Selesai Level';
  }
  return 'Stage Berikutnya';
}

/// Result card shown after a win.
///
/// The primary action advances to the next stage, replays a classic game, or
/// returns to the shell when the level (or the whole campaign) is done.
Future<GameFinishAction?> showWinSheet(
  BuildContext context, {
  required GameController controller,
  required GameOutcome outcome,
  required bool isStage,
}) {
  final isClassic = controller.mode == GameMode.classic;
  final isLastStage = isStage && controller.stage >= kStagesPerLevel;
  final isCampaignEnd = isLastStage && controller.level >= kLevelCount;
  final title = isStage ? 'Stage Selesai!' : 'Permainan Selesai!';
  final primaryLabel = winPrimaryLabel(controller);
  final primaryAction = isClassic
      ? GameFinishAction.next
      : isLastStage
      ? GameFinishAction.back
      : GameFinishAction.next;

  return _showFinishDialog(
    context,
    child: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final scheme = theme.colorScheme;
      final colors = theme.extension<AppColors>();
      return _FinishCard(
        icon: Icons.emoji_events,
        iconBackground: colors?.goldContainer ?? scheme.secondaryContainer,
        iconForeground: colors?.onGoldContainer ?? scheme.onSecondaryContainer,
        title: title,
        subtitle: _subtitle(controller, isStage, isCampaignEnd),
        stats: _stats(controller, outcome),
        primaryLabel: primaryLabel,
        primaryIcon: isClassic
            ? Icons.replay
            : isLastStage
            ? Icons.check
            : Icons.arrow_forward,
        trophy: outcome.trophy,
        onPrimary: () => Navigator.of(dialogContext).pop(primaryAction),
        secondaryLabel: 'Kembali',
        onSecondary: () =>
            Navigator.of(dialogContext).pop(GameFinishAction.back),
        highlight: theme.colorScheme.secondaryContainer,
      );
    },
  );
}

/// Result card shown after the third mistake.
Future<GameFinishAction?> showLoseSheet(
  BuildContext context, {
  required GameController controller,
}) {
  return _showFinishDialog(
    context,
    child: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final scheme = theme.colorScheme;
      return _FinishCard(
        icon: Icons.error_outline,
        iconBackground: scheme.errorContainer,
        iconForeground: scheme.onErrorContainer,
        title: 'Permainan Berakhir',
        subtitle: 'Kesempatan habis. Coba lagi dan tetap teliti!',
        stats: [
          (
            label: 'Waktu',
            value: formatDuration(controller.elapsedSeconds),
            gold: false,
          ),
          (
            label: 'Kesalahan',
            value: '${controller.mistakes} / $kMaxMistakes',
            gold: false,
          ),
        ],
        primaryLabel: 'Coba Lagi',
        primaryIcon: Icons.refresh,
        onPrimary: () =>
            Navigator.of(dialogContext).pop(GameFinishAction.retry),
        secondaryLabel: 'Kembali',
        onSecondary: () =>
            Navigator.of(dialogContext).pop(GameFinishAction.back),
        highlight: scheme.surfaceContainerLow,
      );
    },
  );
}

String _subtitle(GameController controller, bool isStage, bool isCampaignEnd) {
  if (isCampaignEnd) return 'Luar biasa! Kamu menyelesaikan semua level.';
  if (isStage) {
    return 'Level ${controller.level} • Stage ${controller.stage}';
  }
  return 'Puzzle ${controller.difficulty.label.toLowerCase()} selesai.';
}

List<({String label, String value, bool gold})> _stats(
  GameController controller,
  GameOutcome outcome,
) {
  return [
    (
      label: 'Waktu',
      value: formatDuration(controller.elapsedSeconds),
      gold: false,
    ),
    (
      label: 'Kesalahan',
      value: '${controller.mistakes} / $kMaxMistakes',
      gold: false,
    ),
    (
      label: 'Poin',
      value: '+${formatNumber(outcome.pointsAwarded)}',
      gold: true,
    ),
  ];
}

Future<GameFinishAction?> _showFinishDialog(
  BuildContext context, {
  required Widget Function(BuildContext) child,
}) {
  return showAppDialog<GameFinishAction>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return PopScope(
        canPop: false,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadiusXl),
          ),
          insetPadding: const EdgeInsets.all(kPageMargin),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: child(dialogContext),
          ),
        ),
      );
    },
  );
}

class _FinishCard extends StatelessWidget {
  const _FinishCard({
    required this.icon,
    required this.iconBackground,
    required this.iconForeground,
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
    required this.highlight,
    this.stats = const [],
    this.trophy,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconForeground;
  final String title;
  final String subtitle;
  final List<({String label, String value, bool gold})> stats;
  final String primaryLabel;
  final IconData primaryIcon;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;
  final Color highlight;
  final TrophyTier? trophy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = theme.extension<AppColors>();
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: PopIn(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 32, color: iconForeground),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (trophy != null) ...[
              const SizedBox(height: 16),
              FadeSlideIn(
                delay: const Duration(milliseconds: 140),
                slide: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color:
                        colors?.goldContainer ?? scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(kRadiusLg),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.emoji_events,
                        size: 20,
                        color:
                            colors?.onGoldContainer ??
                            scheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Piala ${trophy!.label} diraih!',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color:
                                colors?.onGoldContainer ??
                                scheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (stats.isNotEmpty) ...[
              const SizedBox(height: 20),
              FadeSlideIn(
                delay: const Duration(milliseconds: 190),
                slide: 8,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: highlight,
                    borderRadius: BorderRadius.circular(kRadiusLg),
                  ),
                  child: Row(
                    children: [
                      for (final stat in stats)
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                stat.label,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  stat.value,
                                  style: AppTextStyles.mono.copyWith(
                                    color: stat.gold
                                        ? (theme.extension<AppColors>()?.gold ??
                                              scheme.tertiary)
                                        : scheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            PrimaryButton(
              label: primaryLabel,
              icon: primaryIcon,
              onPressed: onPrimary,
            ),
            const SizedBox(height: 8),
            SecondaryButton(label: secondaryLabel, onPressed: onSecondary),
          ],
        ),
      ),
    );
  }
}
