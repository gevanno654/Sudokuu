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
    _seenMistakes = widget.controller.mistakes;
    _flash = AnimationController(
      vsync: this,
      duration: kBoardFlashDuration,
    )..value = 1;
    _flash.addStatusListener(_onFlashStatus);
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
      _flashCells = const {};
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
    _flash.removeStatusListener(_onFlashStatus);
    _flash.dispose();
    _shake.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final controller = widget.controller;
    final event = controller.flashEvent;
    if (event != _seenFlashEvent) {
      _seenFlashEvent = event;
      setState(() => _flashCells = controller.flashCells);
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

  void _onFlashStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        _flashCells.isNotEmpty &&
        mounted) {
      setState(() => _flashCells = const {});
    }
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
        child: RepaintBoundary(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              _boardRadius - _boardBorderWidth,
            ),
            child: AnimatedBuilder(
              animation: Listenable.merge([widget.controller, _shake]),
              builder: (context, _) {
                final shakeT = _shake.value;
                final shaking =
                    _shakeIndex != null && shakeT > 0 && shakeT < 1;
                final shakeDx = shaking
                    ? math.sin(shakeT * math.pi * 4) * (1 - shakeT) * 4.5
                    : 0.0;
                // A small flash set gets per-cell repaint isolation; a full
                // board repaints every cell anyway, so one layer is cheaper.
                final isolateCellRepaints =
                    _flashCells.isNotEmpty && _flashCells.length < 40;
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
                                    (row * 9 + col == _shakeIndex)
                                        ? shakeDx
                                        : 0,
                                    0,
                                  ),
                                  child: _BoardCell(
                                    controller: widget.controller,
                                    index: row * 9 + col,
                                    row: row,
                                    col: col,
                                    isolateRepaint: isolateCellRepaints,
                                    flashAnimation: _flashCells.contains(
                                      row * 9 + col,
                                    )
                                        ? _flash
                                        : null,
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
      ),
    );
  }
}

const double _flashRiseEnd = 0.24;
const double _flashFadeStart = 0.76;

/// Eases in over 240 ms, holds, then eases out over the final 240 ms.
double _flashStrengthAt(double t) {
  if (t <= 0 || t >= 1) return 0;
  if (t < _flashRiseEnd) {
    return AppMotion.standard.transform(t / _flashRiseEnd);
  }
  if (t < _flashFadeStart) return 1;
  final fade = (t - _flashFadeStart) / (1 - _flashFadeStart);
  return 1 - AppMotion.standard.transform(fade);
}

class _BoardCell extends StatelessWidget {
  const _BoardCell({
    required this.controller,
    required this.index,
    required this.row,
    required this.col,
    required this.isolateRepaint,
    required this.flashAnimation,
  });

  final GameController controller;
  final int index;
  final int row;
  final int col;
  final bool isolateRepaint;
  final Animation<double>? flashAnimation;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = AppColors.of(context);

    final flashing = flashAnimation != null;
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
        child: _DigitText(
          value: value,
          baseColor: baseTextColor,
          flashAnimation: flashAnimation,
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
      child: _CellBackground(
        index: index,
        baseColor: normalBackground,
        flashColor: appColors.flashContainer,
        isolateRepaint: isolateRepaint,
        flashAnimation: flashAnimation,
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

/// Animates only this cell's background, leaving its subtree untouched.
class _CellBackground extends StatelessWidget {
  const _CellBackground({
    required this.index,
    required this.baseColor,
    required this.flashColor,
    required this.isolateRepaint,
    required this.flashAnimation,
    required this.child,
  });

  final int index;
  final Color baseColor;
  final Color flashColor;
  final bool isolateRepaint;
  final Animation<double>? flashAnimation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animation = flashAnimation;
    if (animation == null) {
      return Material(
        key: ValueKey('cell-bg-$index'),
        color: baseColor,
        animationDuration: AppMotion.fast,
        child: child,
      );
    }
    final animated = AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final strength = _flashStrengthAt(animation.value);
        return Material(
          key: ValueKey('cell-bg-$index'),
          color: Color.lerp(baseColor, flashColor, strength),
          animateColor: false,
          child: child,
        );
      },
    );
    return isolateRepaint ? RepaintBoundary(child: animated) : animated;
  }
}

/// Lerps this digit toward white without rebuilding its parent cell.
class _DigitText extends StatelessWidget {
  const _DigitText({
    required this.value,
    required this.baseColor,
    required this.flashAnimation,
  });

  final int value;
  final Color baseColor;
  final Animation<double>? flashAnimation;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineMedium;
    final animation = flashAnimation;
    if (animation == null) {
      return Text('$value', style: style?.copyWith(color: baseColor));
    }
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final strength = _flashStrengthAt(animation.value);
        final color = Color.lerp(baseColor, Colors.white, strength)!;
        return Text('$value', style: style?.copyWith(color: color));
      },
    );
  }
}
