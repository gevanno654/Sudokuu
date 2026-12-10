import 'dart:math';

/// Bitmask-based Sudoku engine. Bit `1 << value` represents digits 1..9.
class SudokuEngine {
  static const int _allDigits = 0x3FE; // bits 1 through 9

  /// Whether [value] may be placed at [index] on [board].
  ///
  /// Returns false when the cell already holds a value, including [value]
  /// itself.
  static bool isValidPlacement(List<int> board, int index, int value) {
    if (index < 0 || index >= 81 || value < 1 || value > 9) return false;
    final row = index ~/ 9;
    final col = index % 9;
    final boxRow = (row ~/ 3) * 3;
    final boxCol = (col ~/ 3) * 3;
    for (var i = 0; i < 9; i++) {
      if (board[row * 9 + i] == value) return false;
      if (board[i * 9 + col] == value) return false;
      if (board[(boxRow + i ~/ 3) * 9 + boxCol + i % 3] == value) {
        return false;
      }
    }
    return true;
  }

  /// Solves [board] and returns a completed copy, or null when unsolvable.
  static List<int>? solve(List<int> board) {
    if (board.length != 81) return null;
    final cells = List<int>.of(board);
    final rows = List<int>.filled(9, 0);
    final cols = List<int>.filled(9, 0);
    final boxes = List<int>.filled(9, 0);
    if (!_buildMasks(cells, rows, cols, boxes)) return null;
    if (!_search(cells, rows, cols, boxes)) return null;
    return cells;
  }

  /// Counts solutions up to [limit]. An empty board with `limit: 2` returns 2.
  static int countSolutions(List<int> board, {int limit = 2}) {
    if (limit <= 0) return 0;
    if (board.length != 81) return 0;
    final cells = List<int>.of(board);
    final rows = List<int>.filled(9, 0);
    final cols = List<int>.filled(9, 0);
    final boxes = List<int>.filled(9, 0);
    if (!_buildMasks(cells, rows, cols, boxes)) return 0;
    return _count(cells, rows, cols, boxes, limit);
  }

  /// Builds a random, complete, valid solution.
  static List<int> generateSolution(Random random) {
    final cells = List<int>.filled(81, 0);
    final rows = List<int>.filled(9, 0);
    final cols = List<int>.filled(9, 0);
    final boxes = List<int>.filled(9, 0);
    _fill(cells, rows, cols, boxes, random);
    return cells;
  }

  static int _boxIndex(int index) =>
      ((index ~/ 9) ~/ 3) * 3 + ((index % 9) ~/ 3);

  static int _countBits(int mask) {
    var count = 0;
    while (mask != 0) {
      count += mask & 1;
      mask >>= 1;
    }
    return count;
  }

  static bool _buildMasks(
    List<int> cells,
    List<int> rows,
    List<int> cols,
    List<int> boxes,
  ) {
    for (var i = 0; i < 81; i++) {
      final value = cells[i];
      if (value == 0) continue;
      if (value < 1 || value > 9) return false;
      final bit = 1 << value;
      final row = i ~/ 9;
      final col = i % 9;
      final box = _boxIndex(i);
      if ((rows[row] & bit) != 0 ||
          (cols[col] & bit) != 0 ||
          (boxes[box] & bit) != 0) {
        return false;
      }
      rows[row] |= bit;
      cols[col] |= bit;
      boxes[box] |= bit;
    }
    return true;
  }

  static bool _search(
    List<int> cells,
    List<int> rows,
    List<int> cols,
    List<int> boxes,
  ) {
    var bestIndex = -1;
    var bestMask = 0;
    var bestCount = 10;
    for (var i = 0; i < 81; i++) {
      if (cells[i] != 0) continue;
      final used = rows[i ~/ 9] | cols[i % 9] | boxes[_boxIndex(i)];
      final available = _allDigits & ~used;
      final count = _countBits(available);
      if (count == 0) return false;
      if (count < bestCount) {
        bestCount = count;
        bestIndex = i;
        bestMask = available;
        if (count == 1) break;
      }
    }
    if (bestIndex == -1) return true;

    final row = bestIndex ~/ 9;
    final col = bestIndex % 9;
    final box = _boxIndex(bestIndex);
    var mask = bestMask;
    while (mask != 0) {
      final bit = mask & -mask;
      mask ^= bit;
      final value = bit.bitLength - 1;
      cells[bestIndex] = value;
      rows[row] |= bit;
      cols[col] |= bit;
      boxes[box] |= bit;
      if (_search(cells, rows, cols, boxes)) return true;
      cells[bestIndex] = 0;
      rows[row] &= ~bit;
      cols[col] &= ~bit;
      boxes[box] &= ~bit;
    }
    return false;
  }

  static int _count(
    List<int> cells,
    List<int> rows,
    List<int> cols,
    List<int> boxes,
    int limit,
  ) {
    var bestIndex = -1;
    var bestMask = 0;
    var bestCount = 10;
    for (var i = 0; i < 81; i++) {
      if (cells[i] != 0) continue;
      final used = rows[i ~/ 9] | cols[i % 9] | boxes[_boxIndex(i)];
      final available = _allDigits & ~used;
      final count = _countBits(available);
      if (count == 0) return 0;
      if (count < bestCount) {
        bestCount = count;
        bestIndex = i;
        bestMask = available;
        if (count == 1) break;
      }
    }
    if (bestIndex == -1) return 1;

    final row = bestIndex ~/ 9;
    final col = bestIndex % 9;
    final box = _boxIndex(bestIndex);
    var total = 0;
    var mask = bestMask;
    while (mask != 0) {
      final bit = mask & -mask;
      mask ^= bit;
      final value = bit.bitLength - 1;
      cells[bestIndex] = value;
      rows[row] |= bit;
      cols[col] |= bit;
      boxes[box] |= bit;
      total += _count(cells, rows, cols, boxes, limit);
      cells[bestIndex] = 0;
      rows[row] &= ~bit;
      cols[col] &= ~bit;
      boxes[box] &= ~bit;
      if (total >= limit) return total;
    }
    return total;
  }

  static bool _fill(
    List<int> cells,
    List<int> rows,
    List<int> cols,
    List<int> boxes,
    Random random,
  ) {
    var index = -1;
    for (var i = 0; i < 81; i++) {
      if (cells[i] == 0) {
        index = i;
        break;
      }
    }
    if (index == -1) return true;

    final candidates = List<int>.generate(9, (i) => i + 1)..shuffle(random);
    final row = index ~/ 9;
    final col = index % 9;
    final box = _boxIndex(index);
    for (final value in candidates) {
      final bit = 1 << value;
      if (((rows[row] | cols[col] | boxes[box]) & bit) != 0) continue;
      cells[index] = value;
      rows[row] |= bit;
      cols[col] |= bit;
      boxes[box] |= bit;
      if (_fill(cells, rows, cols, boxes, random)) return true;
      cells[index] = 0;
      rows[row] &= ~bit;
      cols[col] &= ~bit;
      boxes[box] &= ~bit;
    }
    return false;
  }
}