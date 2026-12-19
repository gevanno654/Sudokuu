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
  late final Animation<double> _flashOpacity;
  late final AnimationController _shake;
  Set<int> _flashCells = const {};
  int _seenFlashEvent = 0;
  int _seenMistakes = 0;
  int? _shakeIndex;
  late int _boardSignature;

  @override
  void initState() {
    super.initState();
    _seenFlashEvent = widget.controller.flashEvent;
    _seenMistakes = widget.controller.mistakes;
    _boardSignature = _signature();
    _flash = AnimationController(vsync: this, duration: kBoardFlashDuration)
      ..value = 1;
    _flashOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0,
          end: 1,
        ).chain(CurveTween(curve: AppMotion.standard)),
        weight: 24,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(1), weight: 52),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1,
          end: 0,
        ).chain(CurveTween(curve: AppMotion.standard)),
        weight: 24,
      ),
    ]).animate(_flash);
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
      _boardSignature = _signature();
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

  int _signature() {
    final controller = widget.controller;
    return Object.hash(
      controller.selectedIndex,
      controller.highlightSame,
      Object.hashAll(controller.entries),
      Object.hashAll(controller.notes),
    );
  }

  void _onControllerChanged() {
    final controller = widget.controller;
    var needsBuild = false;
    final event = controller.flashEvent;
    if (event != _seenFlashEvent) {
      _seenFlashEvent = event;
      _flashCells = controller.flashCells;
      _flash.forward(from: 0);
      needsBuild = true;
    }
    if (controller.mistakes > _seenMistakes) {
      _seenMistakes = controller.mistakes;
      _shakeIndex = controller.selectedIndex;
      _shake.forward(from: 0);
    } else if (controller.mistakes < _seenMistakes) {
      _seenMistakes = controller.mistakes;
    }
    final signature = _signature();
    if (signature != _boardSignature) {
      _boardSignature = signature;
      needsBuild = true;
    }
    if (needsBuild && mounted) setState(() {});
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
          border: Border.all(color: outerBorderColor, width: _boardBorderWidth),
          borderRadius: BorderRadius.circular(_boardRadius),
        ),
        child: RepaintBoundary(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              _boardRadius - _boardBorderWidth,
            ),
            child: AnimatedBuilder(
              animation: _shake,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    child: Column(
                      children: [
                        for (var row = 0; row < 9; row++)
                          Expanded(
                            child: Row(
                              children: [
                                for (var col = 0; col < 9; col++)
                                  Expanded(
                                    child: _BoardCell(
                                      controller: widget.controller,
                                      index: row * 9 + col,
                                      row: row,
                                      col: col,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (_flashCells.isNotEmpty)
                    IgnorePointer(
                      child: ExcludeSemantics(
                        child: RepaintBoundary(
                          child: FadeTransition(
                            key: const ValueKey('flash-overlay'),
                            opacity: _flashOpacity,
                            child: _FlashLayer(
                              controller: widget.controller,
                              cells: _flashCells,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              builder: (context, child) {
                final shakeT = _shake.value;
                final shaking = _shakeIndex != null && shakeT > 0 && shakeT < 1;
                final shakeDx = shaking
                    ? math.sin(shakeT * math.pi * 4) * (1 - shakeT) * 4.5
                    : 0.0;
                return Transform.translate(
                  offset: Offset(shakeDx, 0),
                  child: child,
                );
              },
            ),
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
  });

  final GameController controller;
  final int index;
  final int row;
  final int col;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = AppColors.of(context);

    final selected = controller.isSelected(index);
    final value = controller.entries[index];
    final hasValue = value != 0;
    final selectedWithValue = selected && hasValue;
    final wrong = controller.isWrong(index);
    final sameValue = controller.isSameValue(index);
    final peer = controller.isPeer(index);

    final Color background;
    if (selected && !hasValue) {
      background = scheme.primary;
    } else if (wrong) {
      background = scheme.errorContainer;
    } else if (selectedWithValue) {
      // A filled selection uses a softer tint so the digit stays readable and
      // the cell does not jump out with a full cobalt block.
      background = Color.alphaBlend(
        scheme.primary.withValues(alpha: 0.10),
        scheme.secondaryContainer,
      );
    } else if (sameValue && !selected) {
      background = scheme.secondaryContainer;
    } else if (peer) {
      background = scheme.surfaceContainerLow;
    } else {
      background = scheme.surfaceContainerLowest;
    }

    final given = controller.isGiven(index);
    final notes = controller.notesFor(index);

    final Color textColor;
    if (selected && !hasValue) {
      textColor = scheme.onPrimary;
    } else if (wrong) {
      textColor = scheme.error;
    } else if (given) {
      textColor = scheme.onSurface;
    } else {
      textColor = appColors.playerDigit;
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
        curve: Curves.easeOut,
        builder: (context, t, child) {
          return Opacity(opacity: t.clamp(0.0, 1.0), child: child);
        },
        child: Text(
          '$value',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(color: textColor),
        ),
      );
    } else if (notes.isNotEmpty) {
      final noteColor = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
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
      label:
          'Baris ${row + 1} Kolom ${col + 1}'
          '${value != 0 ? ' angka $value' : ' kosong'}',
      button: true,
      selected: selected,
      child: Material(
        key: ValueKey('cell-bg-$index'),
        color: background,
        animationDuration: AppMotion.fast,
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
              // Filled cells keep their digit colors; selection is a soft tint
              // plus a thin border instead of a heavy cobalt frame.
              AnimatedOpacity(
                opacity: selectedWithValue ? 1 : 0,
                duration: AppMotion.fast,
                curve: AppMotion.emphasized,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: (wrong ? scheme.error : scheme.primary)
                            .withValues(alpha: 0.36),
                        width: 1.6,
                      ),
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

/// Draws the completed cells above the board while one opacity layer fades.
///
/// Keeping the cells static and animating only the fade avoids rebuilding 81
/// cells or swapping their Material colors on every animation frame.
class _FlashLayer extends StatelessWidget {
  const _FlashLayer({required this.controller, required this.cells});

  final GameController controller;
  final Set<int> cells;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final flashColor = AppColors.of(context).flashContainer;
    final textStyle = theme.textTheme.headlineMedium;

    return Column(
      children: [
        for (var row = 0; row < 9; row++)
          Expanded(
            child: Row(
              children: [
                for (var col = 0; col < 9; col++)
                  Expanded(
                    child: cells.contains(row * 9 + col)
                        ? _FlashCell(
                            index: row * 9 + col,
                            row: row,
                            col: col,
                            value: controller.entries[row * 9 + col],
                            flashColor: flashColor,
                            strongLineColor: scheme.onSurface,
                            lineColor: scheme.outlineVariant,
                            textStyle: textStyle,
                          )
                        : const SizedBox.expand(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FlashCell extends StatelessWidget {
  const _FlashCell({
    required this.index,
    required this.row,
    required this.col,
    required this.value,
    required this.flashColor,
    required this.strongLineColor,
    required this.lineColor,
    required this.textStyle,
  });

  final int index;
  final int row;
  final int col;
  final int value;
  final Color flashColor;
  final Color strongLineColor;
  final Color lineColor;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final border = Border(
      right: col == 8
          ? BorderSide.none
          : col == 2 || col == 5
          ? BorderSide(color: strongLineColor, width: 2)
          : BorderSide(color: lineColor),
      bottom: row == 8
          ? BorderSide.none
          : row == 2 || row == 5
          ? BorderSide(color: strongLineColor, width: 2)
          : BorderSide(color: lineColor),
    );

    return ColoredBox(
      key: ValueKey('flash-bg-$index'),
      color: flashColor,
      child: DecoratedBox(
        decoration: BoxDecoration(border: border),
        child: Center(
          child: Text(
            value == 0 ? '' : '$value',
            style: textStyle?.copyWith(color: Colors.white),
          ),
        ),
      ),
    );
  }
}
