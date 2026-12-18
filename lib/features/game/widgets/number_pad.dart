import 'package:flutter/material.dart';

import '../../../core/app_constants.dart';
import '../../../core/app_motion.dart';
import '../../../state/game_controller.dart';
import '../../../widgets/motion.dart';

/// Nine number keys for entering digits.
class NumberPad extends StatelessWidget {
  const NumberPad({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final keyHeight = MediaQuery.sizeOf(context).height < 700 ? 44.0 : 56.0;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final selected = controller.selectedIndex;
        final enabled = controller.status == GameStatus.playing &&
            !controller.isPaused &&
            selected != null &&
            !controller.isLocked(selected);
        return Row(
          children: [
            for (var n = 1; n <= 9; n++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: n == 1 ? 0 : 4),
                  child: SizedBox(
                    height: keyHeight,
                    child: _NumberKey(
                      digit: n,
                      hidden: controller.isDigitComplete(n),
                      enabled: enabled,
                      onTap: () => controller.inputNumber(n),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NumberKey extends StatelessWidget {
  const _NumberKey({
    required this.digit,
    required this.hidden,
    required this.enabled,
    required this.onTap,
  });

  final int digit;
  final bool hidden;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = (theme.textTheme.headlineMedium ?? const TextStyle())
        .copyWith(
      color: enabled ? scheme.primary : scheme.primary.withValues(alpha: 0.4),
    );

    return AnimatedScale(
      scale: hidden ? 0.55 : 1,
      duration: hidden ? AppMotion.exit : AppMotion.enter,
      curve: AppMotion.emphasized,
      child: AnimatedOpacity(
        opacity: hidden ? 0 : 1,
        duration: hidden ? AppMotion.exit : AppMotion.enter,
        curve: Curves.easeOut,
        child: IgnorePointer(
          ignoring: hidden,
          child: ExcludeSemantics(
            excluding: hidden,
            child: PressableScale(
              enabled: enabled && !hidden,
              pressedScale: 0.94,
              child: Material(
                color: scheme.surfaceContainerLowest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(kRadiusMd),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: hidden ? null : ValueKey('num-$digit'),
                  onTap: onTap,
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: AppMotion.fast,
                      curve: Curves.easeOut,
                      style: style,
                      child: Text('$digit'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
