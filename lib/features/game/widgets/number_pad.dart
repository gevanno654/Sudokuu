import 'package:flutter/material.dart';

import '../../../core/app_constants.dart';
import '../../../state/game_controller.dart';

/// Nine number keys for entering digits.
class NumberPad extends StatelessWidget {
  const NumberPad({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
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
                  child: controller.isDigitComplete(n)
                      ? SizedBox(height: keyHeight)
                      : SizedBox(
                          height: keyHeight,
                          child: Material(
                            color: scheme.surfaceContainerLowest,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(kRadiusMd),
                              side: BorderSide(color: scheme.outlineVariant),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              key: ValueKey('num-$n'),
                              onTap: () => controller.inputNumber(n),
                              child: Center(
                                child: Text(
                                  '$n',
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                    color: enabled
                                        ? scheme.primary
                                        : scheme.primary.withValues(alpha: 0.4),
                                  ),
                                ),
                              ),
                            ),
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