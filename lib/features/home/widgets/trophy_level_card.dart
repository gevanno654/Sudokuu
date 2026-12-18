import 'package:flutter/material.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_constants.dart';
import '../../../core/app_theme.dart';
import '../../../data/models/progress.dart';
import '../../../widgets/motion.dart';

/// One level's trophy state: earned, in progress, or locked.
class TrophyLevelCard extends StatelessWidget {
  const TrophyLevelCard({
    super.key,
    required this.level,
    required this.progress,
    required this.onTap,
  });

  final int level;
  final Progress progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = theme.extension<AppColors>();
    final completed = progress.completedStages(level);
    final complete = progress.isLevelComplete(level);
    final unlocked = progress.isLevelUnlocked(level);
    final visualLevel = level.clamp(1, kLevelCount);

    final Color iconBackground;
    final Color iconForeground;
    final IconData icon;
    if (complete) {
      iconBackground = colors?.goldContainer ?? scheme.secondaryContainer;
      iconForeground = colors?.onGoldContainer ?? scheme.onSecondaryContainer;
      icon = Icons.emoji_events;
    } else if (unlocked) {
      iconBackground = scheme.surfaceContainer;
      iconForeground = scheme.onSurfaceVariant;
      icon = Icons.emoji_events;
    } else {
      iconBackground = scheme.surfaceContainer;
      iconForeground = scheme.onSurfaceVariant;
      icon = Icons.lock;
    }

    return PressableScale(
      pressedScale: 0.96,
      child: Material(
        color: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadiusMd),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 20, color: iconForeground),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Level $visualLevel',
                    style: theme.textTheme.labelMedium,
                  ),
                ),
                Text(
                  unlocked ? '$completed/$kStagesPerLevel' : 'Terkunci',
                  style: AppTextStyles.mono.copyWith(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}