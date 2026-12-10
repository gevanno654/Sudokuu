import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';
import '../../../state/game_controller.dart';

/// 9x9 board with block separators, selection, peers, and same-value hints.
class SudokuBoard extends StatelessWidget {
  const SudokuBoard({super.key, required this.controller});

  final GameController controller;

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
          animation: controller,
          builder: (context, _) {
            return Column(
              children: [
                for (var row = 0; row < 9; row++)
                  Expanded(
                    child: Row(
                      children: [
                        for (var col = 0; col < 9; col++)
                          Expanded(
                            child: _BoardCell(
                              controller: controller,
                              index: row * 9 + col,
                              row: row,
                              col: col,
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
  });

  final GameController controller;
  final int index;
  final int row;
  final int col;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final selected = controller.isSelected(index);
    final wrong = controller.isWrong(index);
    final sameValue = controller.isSameValue(index);
    final peer = controller.isPeer(index);

    final Color background;
    if (selected) {
      background = scheme.primary;
    } else if (wrong) {
      background = scheme.errorContainer;
    } else if (sameValue) {
      background = scheme.secondaryContainer;
    } else if (peer) {
      background = scheme.surfaceContainerLow;
    } else {
      background = scheme.surfaceContainerLowest;
    }

    final value = controller.entries[index];
    final given = controller.isGiven(index);
    final notes = controller.notesFor(index);

    Color textColor;
    if (selected) {
      textColor = scheme.onPrimary;
    } else if (wrong) {
      textColor = scheme.error;
    } else if (given) {
      textColor = scheme.onSurface;
    } else {
      textColor = scheme.primary;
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
      final noteColor = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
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
        color: background,
        child: InkWell(
          key: ValueKey('cell-$index'),
          onTap: () => controller.selectCell(index),
          child: DecoratedBox(
            decoration: BoxDecoration(border: border),
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}