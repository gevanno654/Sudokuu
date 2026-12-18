import 'package:flutter/material.dart';

import '../../core/app_constants.dart';
import '../../core/app_motion.dart';
import '../../core/formatters.dart';
import '../../data/models/difficulty.dart';
import '../../widgets/motion.dart';

/// Bottom sheet with the four classic difficulties.
Future<Difficulty?> showDifficultySheet(BuildContext context) {
  return showModalBottomSheet<Difficulty>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(kRadiusXl)),
    ),
    sheetAnimationStyle: const AnimationStyle(
      duration: AppMotion.sheet,
      reverseDuration: AppMotion.enter,
    ),
    builder: (sheetContext) => const _DifficultySheet(),
  );
}

class _DifficultySheet extends StatelessWidget {
  const _DifficultySheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Pilih Kesulitan', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Mode klasik tanpa batas stage. Pilih tingkat tantanganmu.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < Difficulty.values.length; i++) ...[
              FadeSlideIn(
                delay: Duration(milliseconds: 35 * i),
                slide: 10,
                child: _DifficultyCard(
                  difficulty: Difficulty.values[i],
                  onTap: () =>
                      Navigator.of(context).pop(Difficulty.values[i]),
                ),
              ),
              if (i != Difficulty.values.length - 1)
                const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _DifficultyCard extends StatelessWidget {
  const _DifficultyCard({required this.difficulty, required this.onTap});

  final Difficulty difficulty;
  final VoidCallback onTap;

  IconData get _icon => switch (difficulty) {
        Difficulty.easy => Icons.sentiment_satisfied_alt,
        Difficulty.medium => Icons.self_improvement,
        Difficulty.hard => Icons.local_fire_department,
        Difficulty.expert => Icons.workspace_premium,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = difficulty == Difficulty.medium;

    return PressableScale(
      pressedScale: 0.98,
      child: Material(
        color: selected
            ? scheme.secondaryContainer
            : scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadiusMd),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.surfaceContainerLowest
                        : scheme.surfaceContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_icon, size: 20, color: scheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        difficulty.label,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        '${difficulty.givensMin}–${difficulty.givensMax} angka '
                        'terisi',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${formatNumber(difficulty.points)} poin',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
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