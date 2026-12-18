import 'package:flutter/material.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_constants.dart';
import '../../../core/app_motion.dart';
import '../../../core/app_theme.dart';
import '../../../data/models/progress.dart';
import '../../../widgets/motion.dart';

/// Level selector: prev/next controls, trophy box, and jump-to-level title.
class LevelSlider extends StatelessWidget {
  const LevelSlider({
    super.key,
    required this.level,
    required this.currentLevel,
    required this.progress,
    required this.onPrev,
    required this.onNext,
    required this.onPrevTen,
    required this.onNextTen,
    required this.onJump,
  });

  final int level;

  /// Highest level the player may start; later levels are view-only.
  final int currentLevel;
  final Progress progress;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onPrevTen;
  final VoidCallback onNextTen;
  final ValueChanged<int> onJump;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final unlocked = level <= currentLevel;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(kRadiusLg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: [
              _ArrowButton(
                icon: Icons.chevron_left,
                tooltip: 'Level sebelumnya',
                onPressed: level > 1 ? onPrev : null,
                onLongPress: level > 1 ? onPrevTen : null,
              ),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(kRadiusMd),
                  onTap: () => onJump(level),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: AnimatedSwitcher(
                      duration: AppMotion.enter,
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: animation.drive(
                              Tween<double>(begin: 0.96, end: 1.0).chain(
                                CurveTween(curve: AppMotion.emphasized),
                              ),
                            ),
                            child: child,
                          ),
                        );
                      },
                      child: _LevelSummary(
                        key: ValueKey(level),
                        level: level,
                        unlocked: unlocked,
                        completed: progress.completedStages(level),
                      ),
                    ),
                  ),
                ),
              ),
              if (level < kLevelCount)
                _ArrowButton(
                  icon: Icons.chevron_right,
                  tooltip: 'Level berikutnya',
                  onPressed: onNext,
                  onLongPress: onNextTen,
                )
              else
                const SizedBox(width: 40),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final delta in [-1, 0, 1])
              if (level + delta >= 1 && level + delta <= kLevelCount)
                AnimatedContainer(
                  duration: AppMotion.fast,
                  curve: AppMotion.emphasized,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: delta == 0 ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color:
                        delta == 0 ? scheme.primary : scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
          ],
        ),
      ],
    );
  }
}

class _LevelSummary extends StatelessWidget {
  const _LevelSummary({
    super.key,
    required this.level,
    required this.unlocked,
    required this.completed,
  });

  final int level;
  final bool unlocked;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = theme.extension<AppColors>();
    final tier = TrophyTier.forLevel(level);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: unlocked
                ? (colors?.goldContainer ?? scheme.secondaryContainer)
                : scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(kRadiusMd),
          ),
          child: Icon(
            unlocked ? Icons.emoji_events : Icons.lock,
            size: 22,
            color: unlocked
                ? (colors?.onGoldContainer ?? scheme.onSecondaryContainer)
                : scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      'Level $level',
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$completed/$kStagesPerLevel',
                    style: AppTextStyles.mono.copyWith(
                      fontSize: 12,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
              Text(
                unlocked
                    ? 'Piala ${tier.label} • '
                        'Stage $kStagesPerLevel'
                    : 'Piala ${tier.label} • Terkunci',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.onLongPress,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: PressableScale(
        enabled: onPressed != null,
        pressedScale: 0.9,
        child: Material(
          color: scheme.surfaceContainerLowest,
          shape: CircleBorder(side: BorderSide(color: scheme.outlineVariant)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            onLongPress: onLongPress,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                icon,
                size: 20,
                color: onPressed == null
                    ? scheme.onSurfaceVariant.withValues(alpha: 0.4)
                    : scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
