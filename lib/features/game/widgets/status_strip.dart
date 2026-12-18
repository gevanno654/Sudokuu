import 'package:flutter/material.dart';

import '../../../core/app_constants.dart';
import '../../../core/app_motion.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../state/game_controller.dart';

/// Difficulty, mistakes, and timer.
class StatusStrip extends StatelessWidget {
  const StatusStrip({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(kRadiusMd),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Column(
              label: 'Kesulitan',
              labelStyle: labelStyle,
              align: CrossAxisAlignment.start,
              child: Text(
                controller.difficulty.label,
                style: theme.textTheme.labelLarge,
              ),
            ),
          ),
          Expanded(
            child: _Column(
              label: 'Kesalahan',
              labelStyle: labelStyle,
              align: CrossAxisAlignment.center,
              child: AnimatedSwitcher(
                duration: AppMotion.enter,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: animation.drive(
                        Tween<double>(begin: 0.82, end: 1.0).chain(
                          CurveTween(curve: AppMotion.emphasized),
                        ),
                      ),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  '${controller.mistakes} / $kMaxMistakes',
                  key: ValueKey(controller.mistakes),
                  style: AppTextStyles.mono.copyWith(color: scheme.error),
                ),
              ),
            ),
          ),
          Expanded(
            child: _Column(
              label: 'Waktu',
              labelStyle: labelStyle,
              align: CrossAxisAlignment.end,
              child: Text(
                formatDuration(controller.elapsedSeconds),
                style: AppTextStyles.mono.copyWith(color: scheme.onSurface),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Column extends StatelessWidget {
  const _Column({
    required this.label,
    required this.labelStyle,
    required this.align,
    required this.child,
  });

  final String label;
  final TextStyle? labelStyle;
  final CrossAxisAlignment align;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: labelStyle),
        const SizedBox(height: 2),
        child,
      ],
    );
  }
}