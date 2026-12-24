import 'package:flutter/foundation.dart';

import '../core/app_constants.dart';
import '../core/feedback_service.dart';
import '../data/models/difficulty.dart';
import '../data/models/game_session.dart';
import '../data/models/settings.dart';

enum GameStatus { playing, won, lost }

/// Rules and board state for one game.
class GameController extends ChangeNotifier {
  GameController({
    required GameSession session,
    Settings settings = const Settings(),
    FeedbackService feedback = const NoopFeedbackService(),
  }) : _settings = settings,
       _feedback = feedback,
       _mode = session.mode,
       _level = session.level,
       _stage = session.stage,
       _difficulty = session.difficulty,
       puzzle = List<int>.of(session.puzzle),
       solution = List<int>.of(session.solution),
       _board = List<int>.generate(
         81,
         (index) => session.puzzle[index] != 0
             ? session.puzzle[index]
             : session.entries[index],
       ),
       _notes = List<int>.of(session.notes),
       _mistakes = session.mistakes,
       _hintsLeft = session.hintsLeft,
       _elapsedSeconds = session.elapsedSeconds;

  final List<int> puzzle;
  final List<int> solution;

  /// Effective board: givens plus player digits.
  final List<int> _board;
  final List<int> _notes;
  Settings _settings;
  final FeedbackService _feedback;
  final GameMode _mode;
  final int _level;
  final int _stage;
  final Difficulty _difficulty;

  int? _selectedIndex;
  bool _notesMode = false;
  int _mistakes;
  int _hintsLeft;
  int _elapsedSeconds;
  GameStatus _status = GameStatus.playing;
  bool _isPaused = false;
  final Set<int> _flashCells = {};
  int _flashEvent = 0;

  List<int> get entries => _board;
  List<int> get notes => _notes;
  Set<int> get flashCells => Set.unmodifiable(_flashCells);
  int get flashEvent => _flashEvent;
  int? get selectedIndex => _selectedIndex;
  bool get notesMode => _notesMode;
  int get mistakes => _mistakes;
  int get hintsLeft => _hintsLeft;
  int get elapsedSeconds => _elapsedSeconds;
  GameStatus get status => _status;
  bool get isPaused => _isPaused;
  bool get highlightSame => _settings.highlightSame;
  Difficulty get difficulty => _difficulty;
  GameMode get mode => _mode;
  int get level => _level;
  int get stage => _stage;

  bool isGiven(int index) => puzzle[index] != 0;

  /// A cell is locked when it is a given or already holds its solution digit.
  bool isLocked(int index) =>
      isGiven(index) ||
      (_board[index] != 0 && _board[index] == solution[index]);

  bool get canEraseSelected {
    final index = _selectedIndex;
    return index != null && !isLocked(index);
  }

  /// Whether all nine solution cells for [digit] already hold it.
  bool isDigitComplete(int digit) {
    var count = 0;
    for (var i = 0; i < 81; i++) {
      if (solution[i] != digit) continue;
      count++;
      if (_board[i] != digit) return false;
    }
    return count == 9;
  }

  bool isWrong(int index) =>
      !isGiven(index) && _board[index] != 0 && _board[index] != solution[index];

  bool isSelected(int index) => _selectedIndex == index;

  bool isPeer(int index) {
    final selected = _selectedIndex;
    if (selected == null || index == selected) return false;
    return _sameUnit(index, selected);
  }

  bool isSameValue(int index) {
    if (!_settings.highlightSame || _selectedIndex == null) return false;
    final value = _valueAt(index);
    return value != 0 && value == _valueAt(_selectedIndex!);
  }

  List<int> notesFor(int index) => [
    for (var digit = 1; digit <= 9; digit++)
      if ((_notes[index] & (1 << (digit - 1))) != 0) digit,
  ];

  void selectCell(int index) {
    if (index < 0 || index >= 81 || _status != GameStatus.playing) return;
    if (_isPaused) return;
    _selectedIndex = index;
    _feedback.tap();
    notifyListeners();
  }

  void toggleNotesMode() {
    if (_status != GameStatus.playing) return;
    _notesMode = !_notesMode;
    notifyListeners();
  }

  /// Applies new preferences without losing the current game.
  void applySettings(Settings settings) {
    if (settings == _settings) return;
    _settings = settings;
    notifyListeners();
  }

  void inputNumber(int number) {
    final index = _selectedIndex;
    if (_status != GameStatus.playing || _isPaused) return;
    if (index == null || number < 1 || number > 9) return;
    if (isGiven(index)) return;
    if (isLocked(index)) return;

    if (_notesMode) {
      if (_board[index] != 0) return;
      final bit = 1 << (number - 1);
      _notes[index] ^= bit;
      _feedback.tap();
      notifyListeners();
      return;
    }

    // The same wrong digit again removes it; each placement is counted once,
    // so removing does not add a mistake and placing again does.
    if (_board[index] == number) {
      _board[index] = 0;
      _notes[index] = 0;
      notifyListeners();
      return;
    }

    _board[index] = number;
    _notes[index] = 0;

    if (number == solution[index]) {
      _detectCompleted(index, number);
      _feedback.place();
      _clearPeerNotes(index, number);
      if (_isComplete()) {
        _status = GameStatus.won;
        _feedback.win();
      }
    } else {
      _feedback.error();
      _mistakes++;
      if (_mistakes >= kMaxMistakes) {
        _status = GameStatus.lost;
        _feedback.lose();
      }
    }
    notifyListeners();
  }

  void erase() {
    final index = _selectedIndex;
    if (_status != GameStatus.playing || _isPaused || index == null) return;
    if (isLocked(index)) return;
    _board[index] = 0;
    _notes[index] = 0;
    notifyListeners();
  }

  bool useHint() {
    if (_status != GameStatus.playing || _isPaused || _hintsLeft <= 0) {
      return false;
    }

    var index = _selectedIndex;
    if (index == null || isGiven(index) || _board[index] != 0) {
      index = null;
      for (var i = 0; i < 81; i++) {
        if (puzzle[i] == 0 && _board[i] == 0) {
          index = i;
          break;
        }
      }
    }
    if (index == null) return false;

    final value = solution[index];
    _board[index] = value;
    _notes[index] = 0;
    _detectCompleted(index, value);
    _clearPeerNotes(index, value);
    _hintsLeft--;
    _feedback.place();
    if (_isComplete()) {
      _status = GameStatus.won;
      _feedback.win();
    }
    notifyListeners();
    return true;
  }

  void tick() {
    if (_status != GameStatus.playing || _isPaused) return;
    _elapsedSeconds++;
    notifyListeners();
  }

  void pause() {
    if (_status != GameStatus.playing) return;
    _isPaused = true;
    notifyListeners();
  }

  void resume() {
    if (_status != GameStatus.playing) return;
    _isPaused = false;
    notifyListeners();
  }

  GameSession toSession() {
    return GameSession(
      mode: _mode,
      level: _level,
      stage: _stage,
      difficulty: _difficulty,
      puzzle: List<int>.of(puzzle),
      solution: List<int>.of(solution),
      entries: [for (var i = 0; i < 81; i++) puzzle[i] == 0 ? _board[i] : 0],
      notes: List<int>.of(_notes),
      elapsedSeconds: _elapsedSeconds,
      mistakes: _mistakes,
      hintsLeft: _hintsLeft,
      updatedAt: DateTime.now(),
    );
  }

  int _valueAt(int index) => _board[index];

  bool _isComplete() {
    for (var i = 0; i < 81; i++) {
      if (_valueAt(i) != solution[i]) return false;
    }
    return true;
  }

  /// Rows, columns, and boxes take priority over the digit flash. A placement
  /// can complete up to three units at once; only when no unit is completed
  /// does completing all nine copies of the placed digit light those copies.
  void _detectCompleted(int index, int digit) {
    _flashCells.clear();
    if (_isComplete()) {
      _flashCells.addAll(List<int>.generate(81, (cell) => cell));
    } else {
      final completedUnits = _unitsAt(index).where(_isUnitComplete).toList();
      if (completedUnits.isNotEmpty) {
        _flashCells.addAll(completedUnits.expand((unit) => unit));
      } else if (isDigitComplete(digit)) {
        for (var i = 0; i < 81; i++) {
          if (solution[i] == digit) _flashCells.add(i);
        }
      }
    }
    if (_flashCells.isNotEmpty) _flashEvent++;
  }

  /// The row, column, and 3×3 box that contain [index].
  List<List<int>> _unitsAt(int index) {
    final row = index ~/ 9;
    final col = index % 9;
    final boxRow = (row ~/ 3) * 3;
    final boxCol = (col ~/ 3) * 3;
    return [
      [for (var c = 0; c < 9; c++) row * 9 + c],
      [for (var r = 0; r < 9; r++) r * 9 + col],
      [for (var i = 0; i < 9; i++) (boxRow + i ~/ 3) * 9 + boxCol + i % 3],
    ];
  }

  bool _isUnitComplete(List<int> indices) {
    for (final index in indices) {
      if (_board[index] != solution[index]) return false;
    }
    return true;
  }

  void _clearPeerNotes(int index, int digit) {
    final bit = 1 << (digit - 1);
    for (var i = 0; i < 81; i++) {
      if (i == index) continue;
      if (_sameUnit(i, index)) {
        _notes[i] &= ~bit;
      }
    }
  }

  static bool _sameUnit(int a, int b) {
    if (a ~/ 9 == b ~/ 9) return true;
    if (a % 9 == b % 9) return true;
    return _boxOf(a) == _boxOf(b);
  }

  static int _boxOf(int index) => (index ~/ 27) * 3 + (index % 9) ~/ 3;
}
