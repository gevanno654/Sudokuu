import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_constants.dart';
import '../../../core/app_motion.dart';
import '../../../core/app_theme.dart';
import '../../../state/game_controller.dart';

const double _boardRadius = 12;
const double _boardBorderWidth = 2;
const double _outerBorderOpacity = 0.65;

/// 9x9 board with block separators, selection, peers, and same-value hints.
class SudokuBoard extends StatefulWidget {
  const SudokuBoard({super.key, required this.controller});

  final GameController controller;

  @override
  State<SudokuBoard> createState() => _SudokuBoardState();
}

class _SudokuBoardState extends State<SudokuBoard>
    with TickerProviderStateMixin {
  late final AnimationController _flash;
  late final AnimationController _shake;
  Set<int> _flashCells = const {};
  int _seenFlashEvent = 0;
  int _seenMistakes = 0;
  int? _shakeIndex;

  @override
  void initState() {
    super.initState();
    _seenFlashEvent = widget.controller.flashEvent;
    _flashCells = widget.controller.flashCells;
    _seenMistakes = widget.controller.mistakes;
    _flash = AnimationController(
      vsync: this,
      duration: kBoardFlashDuration,
    )..value = 1;
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant SudokuBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      _seenFlashEvent = widget.controller.flashEvent;
      _flashCells = widget.controller.flashCells;
      _seenMistakes = widget.controller.mistakes;
      _shakeIndex = null;
      _flash.value = 1;
      _shake.value = 0;
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _flash.dispose();
    _shake.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final controller = widget.controller;
    final event = controller.flashEvent;
    if (event != _seenFlashEvent) {
      _seenFlashEvent = event;
      _flashCells = controller.flashCells;
      _flash.forward(from: 0);
    }
    if (controller.mistakes > _seenMistakes) {
      _seenMistakes = controller.mistakes;
      _shakeIndex = controller.selectedIndex;
      _shake.forward(from: 0);
    } else if (controller.mistakes < _seenMistakes) {
      _seenMistakes = controller.mistakes;
    }
  }

  static const double _flashRiseEnd = 0.22;
  static const double _flashFadeStart = 0.78;

  /// Eases in over 220 ms, holds, then eases out over the final 220 ms.
  double get _flashStrength {
    if (_flashCells.isEmpty) return 0;
    final t = _flash.value;
    if (t <= 0 || t >= 1) return 0;
    if (t < _flashRiseEnd) {
      return AppMotion.emphasized.transform(t / _flashRiseEnd);
    }
    if (t < _flashFadeStart) return 1;
    final fade = (t - _flashFadeStart) / (1 - _flashFadeStart);
    return 1 - AppMotion.standard.transform(fade);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final outerBorderColor = scheme.onSurface.withValues(
      alpha: _outerBorderOpacity,
    );
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(_boardBorderWidth),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(_boardRadius),
        ),
        foregroundDecoration: BoxDecoration(
          border: Border.all(
            color: outerBorderColor,
            width: _boardBorderWidth,
          ),
          borderRadius: BorderRadius.circular(_boardRadius),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_boardRadius - _boardBorderWidth),
          child: AnimatedBuilder(
            animation: Listenable.merge([widget.controller, _flash, _shake]),
            builder: (context, _) {
              final strength = _flashStrength;
              final shakeT = _shake.value;
              final shaking = _shakeIndex != null && shakeT > 0 && shakeT < 1;
              final shakeDx = shaking
                  ? math.sin(shakeT * math.pi * 4) * (1 - shakeT) * 4.5
                  : 0.0;
              return Column(
                children: [
                  for (var row = 0; row < 9; row++)
                    Expanded(
                      child: Row(
                        children: [
                          for (var col = 0; col < 9; col++)
                            Expanded(
                              child: Transform.translate(
                                offset: Offset(
                                  (row * 9 + col == _shakeIndex) ? shakeDx : 0,
                                  0,
                                ),
                                child: _BoardCell(
                                  controller: widget.controller,
                                  index: row * 9 + col,
                                  row: row,
                                  col: col,
                                  flashStrength:
                                      _flashCells.contains(row * 9 + col)
                                          ? strength
                                          : 0,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BoardCell extends StatelessWidget {
  const _BoardCell({
    required this.controller,
    required this.index,
    required this.row,
    required this.col,
    required this.flashStrength,
  });

  final GameController controller;
  final int index;
  final int row;
  final int col;
  final double flashStrength;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final appColors = AppColors.of(context);

    final flashing = flashStrength > 0;
    final selected = controller.isSelected(index);
    final value = controller.entries[index];
    final hasValue = value != 0;
    final selectedWithValue = selected && hasValue;
    final wrong = controller.isWrong(index);
    final sameValue = controller.isSameValue(index);
    final peer = controller.isPeer(index);

    final Color normalBackground;
    if (selected && !hasValue) {
      normalBackground = scheme.primary;
    } else if (wrong) {
      normalBackground = scheme.errorContainer;
    } else if (sameValue && !selected) {
      normalBackground = scheme.secondaryContainer;
    } else if (peer) {
      normalBackground = scheme.surfaceContainerLow;
    } else {
      normalBackground = scheme.surfaceContainerLowest;
    }
    final background = flashing
        ? Color.lerp(normalBackground, appColors.flashContainer, flashStrength)!
        : normalBackground;

    final given = controller.isGiven(index);
    final notes = controller.notesFor(index);

    final Color baseTextColor;
    if (selected && !hasValue) {
      baseTextColor = scheme.onPrimary;
    } else if (wrong) {
      baseTextColor = scheme.error;
    } else if (given) {
      baseTextColor = scheme.onSurface;
    } else {
      baseTextColor = appColors.playerDigit;
    }
    final textColor = flashing
        ? Color.lerp(baseTextColor, Colors.white, flashStrength)!
        : baseTextColor;

    final border = Border(
      right: col == 8
          ? BorderSide.none
          : col == 2 || col == 5
              ? BorderSide(color: scheme.onSurface, width: 2)
              : BorderSide(color: scheme.outlineVariant),
      bottom: row == 8
          ? BorderSide.none
          : row == 2 || row == 5
              ? BorderSide(color: scheme.onSurface, width: 2)
              : BorderSide(color: scheme.outlineVariant),
    );

    final Widget content;
    if (value != 0) {
      content = TweenAnimationBuilder<double>(
        key: ValueKey('cell-digit-$index-$value'),
        tween: Tween<double>(begin: 0, end: 1),
        duration: AppMotion.enter,
        curve: Curves.easeOutBack,
        builder: (context, t, child) {
          return Transform.scale(
            scale: 0.55 + 0.45 * t,
            child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
          );
        },
        child: Text(
          '$value',
          style: theme.textTheme.headlineMedium?.copyWith(color: textColor),
        ),
      );
    } else if (notes.isNotEmpty) {
      final noteColor =
          selected && !flashing ? scheme.onPrimary : scheme.onSurfaceVariant;
      content = TweenAnimationBuilder<double>(
        key: ValueKey('cell-notes-$index-${notes.join(',')}'),
        tween: Tween<double>(begin: 0, end: 1),
        duration: AppMotion.fast,
        curve: Curves.easeOut,
        builder: (context, t, child) {
          return Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform.scale(scale: 0.9 + 0.1 * t, child: child),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: Column(
            children: [
              for (var n = 0; n < 3; n++)
                Expanded(
                  child: Row(
                    children: [
                      for (var m = 0; m < 3; m++)
                        Expanded(
                          child: Center(
                            child: Text(
                              notes.contains(n * 3 + m + 1)
                                  ? '${n * 3 + m + 1}'
                                  : '',
                              style: AppTextStyles.mono.copyWith(
                                fontSize: 9,
                                height: 1,
                                color: noteColor,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    } else {
      content = const SizedBox.shrink();
    }

    return Semantics(
      label: 'Baris ${row + 1} Kolom ${col + 1}'
          '${value != 0 ? ' angka $value' : ' kosong'}',
      button: true,
      selected: selected,
      child: Material(
        key: ValueKey('cell-bg-$index'),
        color: background,
        animationDuration: AppMotion.fast,
        // During a flash the board already interpolates every frame, so let
        // Material apply the exact color instead of adding a second tween.
        animateColor: !flashing,
        child: InkWell(
          key: ValueKey('cell-$index'),
          onTap: () => controller.selectCell(index),
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(border: border),
                child: Center(child: content),
              ),
              // Keep filled cells readable while selected: show selection with
              // an outline instead of covering the digit's own colors.
              AnimatedOpacity(
                opacity: selectedWithValue ? 1 : 0,
                duration: AppMotion.fast,
                curve: AppMotion.emphasized,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: scheme.primary, width: 2.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
