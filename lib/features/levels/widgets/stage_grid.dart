import 'package:flutter/material.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_constants.dart';
import '../../../core/app_motion.dart';
import '../../../core/app_theme.dart';
import '../../../data/models/progress.dart';
import '../../../widgets/motion.dart';

/// Five-column grid of the 30 stages in one level.
class StageGrid extends StatelessWidget {
  const StageGrid({
    super.key,
    required this.level,
    required this.progress,
    required this.onStageTap,
  });

  final int level;
  final Progress progress;
  final ValueChanged<int> onStageTap;

  @override
  Widget build(BuildContext context) {
    final completed = progress.completedStages(level);
    final unlocked = progress.isLevelUnlocked(level);
    final active = progress.activeStage(level);

    return GridView.count(
      crossAxisCount: 5,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      childAspectRatio: 1.6,
      children: [
        for (var stage = 1; stage <= kStagesPerLevel; stage++)
          _StageTile(
            key: ValueKey('stage-$stage'),
            stage: stage,
            completed: stage <= completed,
            active: stage == active,
            onTap: unlocked && (stage <= completed || stage == active)
                ? () => onStageTap(stage)
                : null,
          ),
      ],
    );
  }
}

class _StageTile extends StatelessWidget {
  const _StageTile({
    super.key,
    required this.stage,
    required this.completed,
    required this.active,
    required this.onTap,
  });

  final int stage;
  final bool completed;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>();
    final scheme = theme.colorScheme;
    final successContainer =
        colors?.successContainer ?? scheme.secondaryContainer;
    final onSuccessContainer =
        colors?.onSuccessContainer ?? scheme.onSecondaryContainer;

    final Color background;
    final Color foreground;
    final Color? borderColor;
    if (completed) {
      background = successContainer;
      foreground = onSuccessContainer;
      borderColor = scheme.outlineVariant;
    } else if (active) {
      background = scheme.primary;
      foreground = scheme.onPrimary;
      borderColor = null;
    } else {
      background = scheme.surfaceContainer;
      foreground = scheme.onSurfaceVariant;
      borderColor = scheme.outlineVariant;
    }

    return PressableScale(
      enabled: onTap != null,
      pressedScale: 0.93,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.emphasized,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(kRadiusMd),
          border: borderColor == null
              ? null
              : Border.all(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(kRadiusMd),
            child: Center(
              child: AnimatedDefaultTextStyle(
                duration: AppMotion.fast,
                curve: Curves.easeOut,
                style: AppTextStyles.mono.copyWith(
                  fontSize: completed || active ? 14 : 12,
                  color: foreground,
                ),
                child: Text('$stage'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
