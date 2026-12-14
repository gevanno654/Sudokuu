/// Fills cells using only naked singles and hidden singles.
///
/// This is a deterministic measure of how far a player can get without
/// guessing: the number of empty cells that basic logic can place.
class LogicalSolver {
  static const int _allDigits = 0x3FE; // bits 1 through 9

  /// Counts how many empty cells [givens] can fill with basic logic.
  static int basicLogicSolvedCount(List<int> givens) {
    if (givens.length != 81) return 0;
    final cells = List<int>.of(givens);
    var solved = 0;

    while (true) {
      final candidates = List<int>.filled(81, 0);
      for (var i = 0; i < 81; i++) {
        if (cells[i] != 0) continue;
        candidates[i] = _candidates(cells, i);
        if (candidates[i] == 0) return solved;
      }

      var progress = false;
      for (var i = 0; i < 81; i++) {
        if (cells[i] != 0) continue;
        final mask = candidates[i];
        if (mask & (mask - 1) == 0) {
          cells[i] = mask.bitLength - 1;
          solved++;
          progress = true;
        }
      }
      if (progress) continue;

      if (_placeOneHiddenSingle(cells, candidates)) {
        solved++;
        continue;
      }
      return solved;
    }
  }

  static int _candidates(List<int> cells, int index) {
    final row = index ~/ 9;
    final col = index % 9;
    final boxRow = (row ~/ 3) * 3;
    final boxCol = (col ~/ 3) * 3;
    var used = 0;
    for (var i = 0; i < 9; i++) {
      used |= 1 << cells[row * 9 + i];
      used |= 1 << cells[i * 9 + col];
      used |= 1 << cells[(boxRow + i ~/ 3) * 9 + boxCol + i % 3];
    }
    return _allDigits & ~used;
  }

  /// Places the first digit that fits exactly one empty cell in a unit.
  ///
  /// Units are scanned rows, then columns, then boxes, and digits 1..9, so
  /// the result is deterministic.
  static bool _placeOneHiddenSingle(List<int> cells, List<int> candidates) {
    for (var unit = 0; unit < 27; unit++) {
      final indices = _unitIndices(unit);
      var used = 0;
      for (final index in indices) {
        if (cells[index] != 0) used |= 1 << cells[index];
      }
      for (var digit = 1; digit <= 9; digit++) {
        final bit = 1 << digit;
        if ((used & bit) != 0) continue;
        int? spot;
        var count = 0;
        for (final index in indices) {
          if (cells[index] != 0) continue;
          if ((candidates[index] & bit) != 0) {
            spot = index;
            count++;
            if (count > 1) break;
          }
        }
        if (count == 1) {
          cells[spot!] = digit;
          return true;
        }
      }
    }
    return false;
  }

  static List<int> _unitIndices(int unit) {
    if (unit < 9) {
      return [for (var col = 0; col < 9; col++) unit * 9 + col];
    }
    if (unit < 18) {
      final col = unit - 9;
      return [for (var row = 0; row < 9; row++) row * 9 + col];
    }
    final box = unit - 18;
    final boxRow = (box ~/ 3) * 3;
    final boxCol = (box % 3) * 3;
    return [
      for (var i = 0; i < 9; i++)
        (boxRow + i ~/ 3) * 9 + boxCol + i % 3,
    ];
  }
}
