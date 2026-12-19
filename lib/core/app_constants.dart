/// Game-wide constants shared by the engine, state, and UI.
const int kLevelCount = 10000;
const int kStagesPerLevel = 30;
const int kMaxMistakes = 3;
const int kHintsPerGame = 3;
const String kAppVersion = '1.0.0';

/// Duration of the dark blue completion flash on the Sudoku board.
const Duration kBoardFlashDuration = Duration(milliseconds: 1000);

/// How long the solved board stays visible before the win sheet appears.
const Duration kWinSheetDelay = Duration(milliseconds: 900);

const String kSettingsKey = 'settings.v1';
const String kProgressKey = 'progress.v1';
const String kSessionKey = 'session.v1';

const double kPageMargin = 20;
const double kRadiusSm = 6;
const double kRadiusMd = 12;
const double kRadiusLg = 16;
const double kRadiusXl = 24;