import 'package:flutter/material.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_theme.dart';
import '../../../state/game_controller.dart';

/// 9x9 board with block separators, selection, peers, and same-value hints.
class SudokuBoard extends StatefulWidget {
  const SudokuBoard({super.key, required this.controller});

  final GameController controller;

  @override
  State<SudokuBoard> createState() => _SudokuBoardState();
}

class _SudokuBoardState extends State<SudokuBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flash;
  Set<int> _flashCells = const {};
  int _seenFlashEvent = 0;

  @override
  void initState() {
    super.initState();
    _seenFlashEvent = widget.controller.flashEvent;
    _flashCells = widget.controller.flashCells;
    _flash = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..value = 1;
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant SudokuBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      _seenFlashEvent = widget.controller.flashEvent;
      _flashCells = widget.controller.flashCells;
      _flash.value = 1;
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _flash.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final event = widget.controller.flashEvent;
    if (event == _seenFlashEvent) return;
    _seenFlashEvent = event;
    _flashCells = widget.controller.flashCells;
    _flash.forward(from: 0);
  }

  /// Full flash for the first 85% of the second, then a linear fade.
  double get _flashStrength {
    if (_flashCells.isEmpty) return 0;
    final t = _flash.value;
    const hold = 0.85;
    if (t < hold) return 1;
    if (t >= 1) return 0;
    return (1 - (t - hold) / (1 - hold)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: scheme.onSurface, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: AnimatedBuilder(
          animation: Listenable.merge([widget.controller, _flash]),
          builder: (context, _) {
            final strength = _flashStrength;
            return Column(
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
                              flashStrength:
                                  _flashCells.contains(row * 9 + col)
                                      ? strength
                                      : 0,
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

    Color textColor;
    if (selected && !flashing && !hasValue) {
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
      content = Text(
        '$value',
        style: theme.textTheme.headlineMedium?.copyWith(color: textColor),
      );
    } else if (notes.isNotEmpty) {
      final noteColor =
          selected && !flashing ? scheme.onPrimary : scheme.onSurfaceVariant;
      content = Padding(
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
                            notes.contains(n * 3 + m + 1) ? '${n * 3 + m + 1}' : '',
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
              if (selectedWithValue)
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: scheme.primary, width: 2.5),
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
