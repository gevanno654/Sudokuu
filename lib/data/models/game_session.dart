import '../../core/app_constants.dart';
import 'difficulty.dart';

/// Whether a game is a one-off classic round or a campaign stage.
enum GameMode { classic, stage }

/// A resumable game. Every cell list holds exactly 81 entries in row-major
/// order, with 0 meaning empty.
class GameSession {
  GameSession({
    required this.mode,
    required this.difficulty,
    required this.puzzle,
    required this.solution,
    required this.entries,
    required this.notes,
    required this.updatedAt,
    this.level = 0,
    this.stage = 0,
    this.elapsedSeconds = 0,
    this.mistakes = 0,
    this.hintsLeft = kHintsPerGame,
  })  : assert(puzzle.length == 81, 'puzzle must have 81 cells'),
        assert(solution.length == 81, 'solution must have 81 cells'),
        assert(entries.length == 81, 'entries must have 81 cells'),
        assert(notes.length == 81, 'notes must have 81 cells');

  final GameMode mode;
  final int level;
  final int stage;
  final Difficulty difficulty;
  final List<int> puzzle;
  final List<int> solution;
  final List<int> entries;
  final List<int> notes;
  final int elapsedSeconds;
  final int mistakes;
  final int hintsLeft;
  final DateTime updatedAt;

  GameSession copyWith({
    GameMode? mode,
    int? level,
    int? stage,
    Difficulty? difficulty,
    List<int>? puzzle,
    List<int>? solution,
    List<int>? entries,
    List<int>? notes,
    int? elapsedSeconds,
    int? mistakes,
    int? hintsLeft,
    DateTime? updatedAt,
  }) {
    return GameSession(
      mode: mode ?? this.mode,
      level: level ?? this.level,
      stage: stage ?? this.stage,
      difficulty: difficulty ?? this.difficulty,
      puzzle: puzzle ?? this.puzzle,
      solution: solution ?? this.solution,
      entries: entries ?? this.entries,
      notes: notes ?? this.notes,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      mistakes: mistakes ?? this.mistakes,
      hintsLeft: hintsLeft ?? this.hintsLeft,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'level': level,
        'stage': stage,
        'difficulty': difficulty.name,
        'puzzle': puzzle,
        'solution': solution,
        'entries': entries,
        'notes': notes,
        'elapsedSeconds': elapsedSeconds,
        'mistakes': mistakes,
        'hintsLeft': hintsLeft,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory GameSession.fromJson(Map<String, dynamic> json) {
    return GameSession(
      mode: GameMode.values.byName(json['mode'] as String),
      level: json['level'] as int,
      stage: json['stage'] as int,
      difficulty: Difficulty.fromName(json['difficulty'] as String),
      puzzle: _cells(json['puzzle'], 'puzzle'),
      solution: _cells(json['solution'], 'solution'),
      entries: _cells(json['entries'], 'entries'),
      notes: _cells(json['notes'], 'notes'),
      elapsedSeconds: json['elapsedSeconds'] as int,
      mistakes: json['mistakes'] as int,
      hintsLeft: json['hintsLeft'] as int,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  static List<int> _cells(Object? value, String field) {
    if (value is! List || value.length != 81) {
      throw ArgumentError.value(value, field, 'Expected 81 cells');
    }
    return [for (final cell in value) (cell as num).toInt()];
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GameSession &&
        other.mode == mode &&
        other.level == level &&
        other.stage == stage &&
        other.difficulty == difficulty &&
        _listEquals(other.puzzle, puzzle) &&
        _listEquals(other.solution, solution) &&
        _listEquals(other.entries, entries) &&
        _listEquals(other.notes, notes) &&
        other.elapsedSeconds == elapsedSeconds &&
        other.mistakes == mistakes &&
        other.hintsLeft == hintsLeft &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
        mode,
        level,
        stage,
        difficulty,
        Object.hashAll(puzzle),
        Object.hashAll(solution),
        Object.hashAll(entries),
        Object.hashAll(notes),
        elapsedSeconds,
        mistakes,
        hintsLeft,
        updatedAt,
      );

  static bool _listEquals(List<int> a, List<int> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}