import 'package:flutter/material.dart';

import '../../../core/app_constants.dart';
import '../../../core/app_motion.dart';
import '../../../core/app_theme.dart';
import '../../../state/game_controller.dart';
import '../../../widgets/motion.dart';

/// Erase, notes toggle, and hint tools shown above the number pad.
class ToolsRow extends StatelessWidget {
  const ToolsRow({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final playing = controller.status == GameStatus.playing;
        final notesOn = controller.notesMode;
        final hintAvailable = controller.hintsLeft > 0;
        final canErase = playing && controller.canEraseSelected;
        return Row(
          children: [
            Expanded(
              child: _ToolCard(
                icon: Icons.backspace_outlined,
                label: 'Hapus',
                onTap: canErase ? controller.erase : null,
                dimmed: !controller.canEraseSelected,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ToolCard(
                icon: Icons.edit_note,
                label: 'Catatan',
                active: notesOn,
                onTap: playing ? controller.toggleNotesMode : null,
                badge: _Badge(
                  text: notesOn ? 'ON' : 'OFF',
                  background: notesOn
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.surfaceContainer,
                  foreground: notesOn
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ToolCard(
                icon: Icons.lightbulb,
                label: 'Petunjuk',
                onTap: playing && hintAvailable ? controller.useHint : null,
                dimmed: !hintAvailable,
                badge: _Badge(
                  text: '${controller.hintsLeft}',
                  background: Theme.of(context).colorScheme.primary,
                  foreground: Theme.of(context).colorScheme.onPrimary,
                  mono: true,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.active = false,
    this.dimmed = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? badge;
  final bool active;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = active ? scheme.onSecondaryContainer : scheme.onSurface;

    return PressableScale(
      enabled: onTap != null,
      child: AnimatedOpacity(
        opacity: dimmed ? 0.5 : 1,
        duration: AppMotion.fast,
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.emphasized,
          decoration: BoxDecoration(
            color: active
                ? scheme.secondaryContainer
                : scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(kRadiusMd),
            border: Border.all(
              color: active ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(kRadiusMd),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 8,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: 22, color: foreground),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              label,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: foreground,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (badge != null)
                    Positioned(top: 6, right: 8, child: badge!),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.text,
    required this.background,
    required this.foreground,
    this.mono = false,
  });

  final String text;
  final Color background;
  final Color foreground;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      color: foreground,
      fontWeight: FontWeight.w700,
    );
    final textStyle = mono
        ? AppTextStyles.mono.copyWith(
            fontSize: 11,
            color: foreground,
          )
        : style;

    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.emphasized,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 160),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: animation.drive(
                Tween<double>(begin: 0.78, end: 1.0)
                    .chain(CurveTween(curve: AppMotion.emphasized)),
              ),
              child: child,
            ),
          );
        },
        child: Text(
          text,
          key: ValueKey(text),
          style: textStyle,
        ),
      ),
    );
  }
}
