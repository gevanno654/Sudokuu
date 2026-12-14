# Sudokuu Revisi 2026-12-14 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Terapkan delapan revisi permainan (kilat unit selesai, input salah yang bisa dibatalkan, kunci angka benar, number pad pintar, suara selektif, warna pemain, generator lebih mudah, dan pengaturan yang disederhanakan) tanpa mengubah struktur level, poin, atau piala.

**Architecture:** Aturan baru hidup di `GameController`; generator memakai solver logika dasar untuk memilih kandidat terbaik; widget papan/NumberPad/ToolsRow mengonsumsi API controller baru; warna pemain dan kilat menjadi token semantik di `AppColors`.

**Tech Stack:** Flutter 3.38.6 / Dart 3.10.7, provider, shared_preferences, audioplayers, flutter_localizations. Tanpa paket baru.

**Spec:** `docs/superpowers/specs/2026-12-14-sudokuu-revisi-design.md` (dan spec utama `docs/superpowers/specs/2026-12-10-sudokuu-design.md` yang diperbarui bertahap).

## Global Constraints

- SDK: `& 'C:\Users\Gevanno\dev\flutter\bin\flutter.bat' ...` di PowerShell; PowerShell bisa melaporkan exit 1 karena stderr walau Flutter sukses — cek artefak/hasil tes.
- Jumlah angka awal tidak berubah: Mudah 38 (38–42), Sedang 32 (32–36), Sulit 27 (27–31), Ahli 23 (23–26). Bobot stage tetap Sedang 20 / Sulit 40 / Ahli 40.
- Tidak ada paket, layanan online, iklan, atau aset suara baru. Satu aset suara tekan dihapus.
- Semua copy tetap Bahasa Indonesia; warna paper-and-ink (`surface` `#FAF8FF`, cobalt `#004AC6`, emas hanya piala/poin).
- Generator tetap deterministik per seed dan tanpa pemotongan berbasis jam.
- Sesi lama harus tetap bisa dilanjutkan; kunci `autoClearNotes` lama diabaikan dan perilaku selalu aktif.
- Setiap task berakhir dengan `flutter analyze` bersih dan tes terkait hijau, lalu commit terpisah.
- Tes widget berjalan pada viewport 800×600; jangan mengandalkan widget yang berada di luar viewport tanpa `ensureVisible`.

## Review Focus

- Menekan angka yang sama berulang cepat (salah → hapus → taruh lagi; benar → tekan angka lain) tidak boleh menambah kesalahan ganda atau mengubah sel benar.
- Penempatan yang menyelesaikan beberapa unit sekaligus, atau lewat Petunjuk, memicu kilat yang benar dan berhenti setelah 1 detik tanpa menyisakan warna.
- Melanjutkan sesi lama (entri benar sudah ada, pengaturan lama `autoClearNotes: false`, angka hampir lengkap) tetap menjalankan aturan baru dan tetap membersihkan catatan peer.
- Number pad saat angka tinggal satu, mode Catatan, atau sel terkunci: tombol yang hilang tidak menggeser tombol lain dan tidak memicu input.
- Generator dengan seed stage nyata di semua kesulitan: tetap unik, dalam rentang, deterministik, dan waktu pembuatan tidak melewati target.

---

### Task 1: Generator memilih kandidat dengan jalan logika termudah

**Files:**
- Create: `lib/engine/logical_solver.dart`
- Create: `test/engine/logical_solver_test.dart`
- Modify: `lib/engine/puzzle_generator.dart`
- Modify: `test/engine/puzzle_generator_test.dart`
- Modify: `docs/superpowers/specs/2026-12-10-sudokuu-design.md` (§7.2, §11)

**Interfaces:**
- Produces: `class LogicalSolver { static int basicLogicSolvedCount(List<int> givens); }` — jumlah sel kosong yang bisa diisi hanya dengan naked single + hidden single.
- Produces: `static GeneratedPuzzle PuzzleGenerator.pickEasiest(List<GeneratedPuzzle> candidates, GeneratedPuzzle fallback)` — memilih skor tertinggi; seri memilih kandidat paling awal; daftar kosong mengembalikan `fallback`.
- Keeps: `PuzzleGenerator.generate({required Difficulty difficulty, required int seed, int maxAttempts = 12})` dengan signature sama.

- [ ] **Step 1: Write failing solver tests**

```dart
// test/engine/logical_solver_test.dart
test('fills a nearly complete grid with a basic single', () {
  final solution = SudokuEngine.generateSolution(Random(1));
  final givens = List<int>.of(solution)..[40] = 0;
  expect(LogicalSolver.basicLogicSolvedCount(givens), 1);
});

test('cannot finish a puzzle that needs advanced techniques', () {
  const hardest =
      '800000000003600000070090200050007000000045700000100030001000068008500010090000400';
  final givens = hardest.split('').map(int.parse).toList();
  expect(LogicalSolver.basicLogicSolvedCount(givens), lessThan(58));
  expect(
    LogicalSolver.basicLogicSolvedCount(givens),
    LogicalSolver.basicLogicSolvedCount(givens),
  );
});

test('an empty-cell-free grid scores zero', () {
  final solution = SudokuEngine.generateSolution(Random(2));
  expect(LogicalSolver.basicLogicSolvedCount(solution), 0);
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/engine/logical_solver_test.dart`
Expected: FAIL — `LogicalSolver` is not defined.

- [ ] **Step 3: Implement `LogicalSolver.basicLogicSolvedCount`**

Perilaku: salin `givens`, hitung mask kandidat per sel dari baris/kolom/kotak; ulangi (a) isi semua naked single (tepat satu kandidat), lalu (b) semua hidden single (satu angka hanya punya satu sel kandidat dalam satu unit), sampai tidak ada kemajuan; kembalikan jumlah sel yang terisi. Iterasi indeks 0–80 dan angka 1–9 agar deterministik. Jika sel kosong tidak punya kandidat, berhenti.

- [ ] **Step 4: Run solver tests to verify they pass**

Run: `flutter test test/engine/logical_solver_test.dart`
Expected: PASS (3 tests).

- [ ] **Step 5: Write failing selection tests**

```dart
// tambahkan di test/engine/puzzle_generator_test.dart
test('pickEasiest prefers the candidate with more basic-logic cells', () {
  final solution = SudokuEngine.generateSolution(Random(3));
  final almostFull = List<int>.of(solution);
  for (final i in [1, 2, 3, 4, 5]) {
    almostFull[i] = 0;
  }
  final easy = GeneratedPuzzle(
    givens: almostFull,
    solution: solution,
    difficulty: Difficulty.expert,
  );
  final hard = GeneratedPuzzle(
    givens: List<int>.filled(81, 0)..[0] = solution[0],
    solution: solution,
    difficulty: Difficulty.expert,
  );
  expect(PuzzleGenerator.pickEasiest([hard, easy], hard), same(easy));
  expect(PuzzleGenerator.pickEasiest([], hard), same(hard));
});
```

Juga pertahankan tes range/keunikan/determinisme yang sudah ada; tambahkan asersi bahwa skor puzzle hasil `generate` tidak negatif dan tidak melebihi jumlah sel kosong.

- [ ] **Step 6: Run generator tests to verify they fail**

Run: `flutter test test/engine/puzzle_generator_test.dart`
Expected: FAIL — `pickEasiest` tidak ada.

- [ ] **Step 7: Implement selection in `PuzzleGenerator`**

Di `generate`: untuk setiap percobaan, simpan kandidat dengan givens paling sedikit sebagai `fallback`; bila kandidat berada dalam rentang, kumpulkan; setelah loop, panggil `pickEasiest(inRange, fallback)`. Berhenti lebih awal hanya bila skor kandidat sama dengan `81 - givensCount` (seluruh papan selesai dengan logika dasar). `pickEasiest` menghitung `LogicalSolver.basicLogicSolvedCount` dan memilih skor tertinggi (seri → paling awal).

- [ ] **Step 8: Run engine tests**

Run: `flutter test test/engine`
Expected: semua PASS.

- [ ] **Step 9: Measure generation time**

Buat sementara `test/engine/_benchmark_test.dart` yang menghasilkan 12 seed untuk tiap kesulitan (mis. seed `level * 1000 + stage` untuk level 1, 500, 1000) dan mencetak waktu maksimum per kesulitan; jalankan `flutter test test/engine/_benchmark_test.dart`, catat hasil, lalu hapus file. Bila waktu debug maksimum > 8 detik, turunkan default `maxAttempts` bertahap (6 → 4 → 3), ukur ulang sampai ≤ 8 detik, dan catat nilai final itu di spec §7.2. Jangan memakai batas waktu di dalam kode generator.

- [ ] **Step 10: Update spec and commit**

Perbarui §7.2 (pemilihan kandidat dengan skor logika dasar, early-exit, batas percobaan hasil pengukuran) dan §11 (tes solver/pemilihan). Lalu:

```bash
git add lib/engine test/engine docs/superpowers/specs/2026-12-10-sudokuu-design.md
git commit -m "feat: prefer puzzles with an easier basic-logic path"
```

---

### Task 2: Aturan input salah, kunci angka benar, dan angka lengkap

**Files:**
- Modify: `lib/state/game_controller.dart`
- Modify: `test/state/game_controller_test.dart`
- Modify: `docs/superpowers/specs/2026-12-10-sudokuu-design.md` (§7.6, §7.10)

**Interfaces:**
- Produces: `bool isLocked(int index)` — benar untuk sel bawaan atau sel yang sudah berisi angka solusi.
- Produces: `bool get canEraseSelected` — `selectedIndex != null && !isLocked(selectedIndex!)`.
- Produces: `bool isDigitComplete(int digit)` — kesembilan sel solusi untuk `digit` sudah berisi digit itu.
- Changes: `inputNumber(int number)` dan `erase()` mengikuti aturan baru.

- [ ] **Step 1: Write failing controller tests**

Ganti tes `re-entering the same wrong digit...` dengan (tambahkan import `dart:math` dan `package:sudokuu/engine/sudoku_engine.dart` di tes):

```dart
test('pressing the same wrong digit again clears it without a new mistake', () {
  final c = GameController(session: fixtureSession());
  c.selectCell(2);
  c.inputNumber(9);
  expect(c.mistakes, 1);
  c.inputNumber(9);
  expect(c.entries[2], 0);
  expect(c.mistakes, 1);
  c.inputNumber(9);
  expect(c.entries[2], 9);
  expect(c.mistakes, 2);
});

test('a different wrong digit replaces and adds a mistake', () {
  final c = GameController(session: fixtureSession());
  c.selectCell(2);
  c.inputNumber(9);
  c.inputNumber(8);
  expect(c.entries[2], 8);
  expect(c.mistakes, 2);
});

test('a correct entry is locked against other digits and erase', () {
  final c = GameController(session: fixtureSession());
  c.selectCell(2);
  c.inputNumber(1);
  expect(c.isLocked(2), isTrue);
  expect(c.canEraseSelected, isFalse);
  c.inputNumber(9);
  c.erase();
  expect(c.entries[2], 1);
  expect(c.mistakes, 0);
});

test('erase still clears wrong entries and notes', () {
  final c = GameController(session: fixtureSession());
  c.selectCell(2);
  c.inputNumber(9);
  c.erase();
  expect(c.entries[2], 0);
  c.toggleNotesMode();
  c.inputNumber(4);
  c.toggleNotesMode();
  expect(c.canEraseSelected, isTrue);
  c.erase();
  expect(c.notesFor(2), isEmpty);
});

test('a digit is complete when all nine of its solution cells hold it', () {
  final solution = SudokuEngine.generateSolution(Random(5));
  final ones = [
    for (var i = 0; i < 81; i++)
      if (solution[i] == 1) i,
  ];
  final other = solution.indexOf(2);
  final puzzle = List<int>.of(solution)
    ..[ones.last] = 0
    ..[other] = 0;
  final c = GameController(
    session: fixtureSession(puzzle: puzzle, solution: solution),
  );
  expect(c.isDigitComplete(1), isFalse);
  c.selectCell(ones.last);
  c.inputNumber(1);
  expect(c.isDigitComplete(1), isTrue);
  expect(c.status, GameStatus.playing);
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/state/game_controller_test.dart`
Expected: FAIL — API baru belum ada dan perilaku lama masih menimpa angka benar.

- [ ] **Step 3: Implement the rules**

Di `inputNumber` (mode normal): kembalikan lebih awal bila `isLocked(index)`; bila `_board[index] == number` (berarti angka salah yang sama) kosongkan sel dan catatannya, lalu `notifyListeners` tanpa kesalahan/suara; selain itu lanjutkan penempatan lama. Di `erase`: kembalikan lebih awal bila `isLocked(index)`. Tambahkan `canEraseSelected` dan `isDigitComplete` sesuai Interfaces. `selectCell` dan `useHint` tidak berubah.

- [ ] **Step 4: Run controller tests**

Run: `flutter test test/state/game_controller_test.dart`
Expected: PASS.

- [ ] **Step 5: Update spec and commit**

Perbarui §7.6 (angka salah ditekan lagi = hapus; angka benar terkunci; Hapus tidak menghapus sel benar; angka lengkap) dan §7.10 bila perlu. Lalu:

```bash
git add lib/state/game_controller.dart test/state/game_controller_test.dart docs/superpowers/specs/2026-12-10-sudokuu-design.md
git commit -m "feat: make wrong digits toggle off and lock correct entries"
```

---

### Task 3: Event kilat unit selesai di controller

**Files:**
- Modify: `lib/state/game_controller.dart`
- Modify: `test/state/game_controller_test.dart`
- Modify: `docs/superpowers/specs/2026-12-10-sudokuu-design.md` (§7.6)

**Interfaces:**
- Produces: `int get flashEvent` — bertambah setiap ada unit yang baru selesai.
- Produces: `Set<int> get flashCells` — sel-sel unit yang baru selesai pada event terakhir (read-only).
- Consumes: `isLocked`, aturan input dari Task 2.

- [ ] **Step 1: Write failing flash tests**

```dart
test('completing a row records the cells and bumps the event', () {
  final solution = List<int>.filled(81, 1);
  final puzzle = List<int>.filled(81, 1)..[0] = 0;
  final c = GameController(
    session: fixtureSession(puzzle: puzzle, solution: solution),
  );
  expect(c.flashEvent, 0);
  c.selectCell(0);
  c.inputNumber(1);
  expect(c.flashEvent, 1);
  expect(c.flashCells, containsAll([0, 1, 2, 3, 4, 5, 6, 7, 8]));
});

test('one placement can complete a row, column, and box at once', () {
  final solution = List<int>.filled(81, 1);
  final puzzle = List<int>.filled(81, 1);
  for (var i = 0; i < 9; i++) {
    puzzle[i] = 0; // row 0
    puzzle[i * 9] = 0; // column 0
  }
  for (final i in [9, 10, 11, 18, 19, 20]) {
    puzzle[i] = 0; // box 0
  }
  puzzle[0] = 0;
  final c = GameController(
    session: fixtureSession(puzzle: puzzle, solution: solution),
  );
  c.selectCell(0);
  c.inputNumber(1);
  expect(c.flashEvent, 1);
  expect(c.flashCells, containsAll([0, 8, 9, 20, 72]));
  expect(c.flashCells.length, 21); // 9 + 9 + 9 minus 6 irisan
});

test('an incomplete unit does not bump the event', () {
  final c = GameController(session: fixtureSession());
  c.selectCell(2);
  c.inputNumber(1);
  expect(c.flashEvent, 0);
  expect(c.flashCells, isEmpty);
});

test('a hint that completes a row also flashes', () {
  final solution = List<int>.filled(81, 1);
  final puzzle = List<int>.filled(81, 1)..[0] = 0;
  final c = GameController(
    session: fixtureSession(puzzle: puzzle, solution: solution),
  );
  c.selectCell(0);
  expect(c.useHint(), isTrue);
  expect(c.flashEvent, 1);
  expect(c.flashCells, contains(0));
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/state/game_controller_test.dart`
Expected: FAIL — `flashEvent`/`flashCells` belum ada.

- [ ] **Step 3: Implement flash detection**

Tambahkan `_flashCells` dan `_flashEvent`; panggil deteksi setelah penempatan benar di `inputNumber` dan `useHint`. Deteksi: kosongkan `_flashCells`, periksa baris/kolom/kotak dari indeks yang baru diisi; tambahkan seluruh sel unit yang kesembilan nilainya sama dengan solusi; bila ada isi, naikkan `flashEvent`.

- [ ] **Step 4: Run controller tests**

Run: `flutter test test/state/game_controller_test.dart`
Expected: PASS.

- [ ] **Step 5: Update spec and commit**

Perbarui §7.6 (kilat baris/kolom/kotak, termasuk Petunjuk, beberapa unit sekaligus). Lalu:

```bash
git add lib/state/game_controller.dart test/state/game_controller_test.dart docs/superpowers/specs/2026-12-10-sudokuu-design.md
git commit -m "feat: track completed units for a flash animation"
```

---

### Task 4: Animasi kilat dan warna angka pemain

**Files:**
- Modify: `lib/core/app_colors.dart`
- Modify: `lib/core/app_theme.dart`
- Modify: `lib/features/game/widgets/sudoku_board.dart`
- Modify: `test/app_theme_test.dart`
- Modify: `test/features/game_board_test.dart`
- Modify: `docs/superpowers/specs/2026-12-10-sudokuu-design.md` (§8)

**Interfaces:**
- Adds to `AppColors`: `Color playerDigit`, `Color flashContainer` (wajib di konstruktor, `copyWith`, `lerp`).
- Produces: setiap sel papan memiliki `Material` berkunci `ValueKey('cell-bg-$index')` untuk tes.
- Keeps: `SudokuBoard({super.key, required GameController controller})`.

- [ ] **Step 1: Write failing theme tests**

```dart
// test/app_theme_test.dart — di tes terang
expect(AppColors.of(context).playerDigit, const Color(0xFF2563EB));
expect(AppColors.of(context).flashContainer, const Color(0xFFD6E4FF));
// di tes gelap
expect(AppColors.of(context).playerDigit, const Color(0xFF8AB4F8));
expect(AppColors.of(context).flashContainer, const Color(0xFF1E3A5F));
```

- [ ] **Step 2: Run theme tests to verify they fail**

Run: `flutter test test/app_theme_test.dart`
Expected: FAIL — properti belum ada.

- [ ] **Step 3: Implement theme tokens**

Tambahkan field ke `AppColors` (konstruktor, `copyWith`, `lerp`). Di `AppTheme`, ganti `_semantic` statis dengan `AppColors _semantic(Brightness)` yang memilih `playerDigit`/`flashContainer` sesuai brightness; `_build` memakai `extensions: [ _semantic(brightness) ]`. Emas dan success tetap sama.

- [ ] **Step 4: Write failing board tests**

```dart
// test/features/game_board_test.dart
testWidgets('player digits use the player color while givens stay neutral', (tester) async {
  final app = await testApp();
  final entries = List<int>.filled(81, 0)..[2] = 1;
  final controller = GameController(session: fixtureSession(entries: entries));
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: SudokuBoard(controller: controller)),
    ),
  );
  final context = tester.element(find.byType(SudokuBoard));
  final text = tester.widget<Text>(
    find.descendant(of: find.byKey(const ValueKey('cell-2')), matching: find.text('1')),
  );
  expect(text.style?.color, AppColors.of(context).playerDigit);
});

testWidgets('a completed unit flashes then returns to normal', (tester) async {
  // Row 0 is one cell short; filling it does not win the game.
  final solution = List<int>.filled(81, 1);
  final puzzle = List<int>.filled(81, 0);
  for (var col = 1; col < 9; col++) {
    puzzle[col] = 1;
  }
  final controller = GameController(
    session: fixtureSession(puzzle: puzzle, solution: solution),
  );
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: SudokuBoard(controller: controller)),
    ),
  );
  controller.selectCell(0);
  controller.inputNumber(1);
  await tester.pump(const Duration(milliseconds: 100));
  final context = tester.element(find.byType(SudokuBoard));
  final flashMaterial = tester.widget<Material>(
    find.byKey(const ValueKey('cell-bg-1')),
  );
  expect(flashMaterial.color, AppColors.of(context).flashContainer);
  await tester.pump(const Duration(milliseconds: 1100));
  final normalMaterial = tester.widget<Material>(
    find.byKey(const ValueKey('cell-bg-1')),
  );
  // Cell 1 is a peer of the still-selected cell 0.
  expect(
    normalMaterial.color,
    Theme.of(context).colorScheme.surfaceContainerLow,
  );
});
```

- [ ] **Step 5: Run board tests to verify they fail**

Run: `flutter test test/features/game_board_test.dart`
Expected: FAIL — warna pemain masih `scheme.primary` dan belum ada animasi.

- [ ] **Step 6: Implement board animation and colors**

Jadikan `SudokuBoard` stateful: `AnimationController(duration: 1s)`, dengarkan `controller.flashEvent`, salin `flashCells` saat event berubah, jalankan `forward(from: 0)`. Bangun dengan `AnimatedBuilder(animation: Listenable.merge([controller, _flash]))`. Kekuatan kilat: 1 untuk 85% durasi pertama, lalu turun linear ke 0 pada 15% terakhir. Sel yang berkilat memakai latar campuran `normal → flashContainer` dan teks non-pilihan (bawaan `onSurface`, pemain `playerDigit`). Setelah animasi selesai, tampilan normal kembali. Tambahkan `key: ValueKey('cell-bg-$index')` pada `Material` sel. Gunakan `AppColors.of(context).playerDigit` untuk angka pemain.

- [ ] **Step 7: Run board and theme tests**

Run: `flutter test test/features/game_board_test.dart test/app_theme_test.dart`
Expected: PASS.

- [ ] **Step 8: Update spec and commit**

Perbarui §8 Permainan (warna pemain `#2563EB`/`#8AB4F8`, kilat biru muda 1 detik). Lalu:

```bash
git add lib/core lib/features/game/widgets/sudoku_board.dart test/app_theme_test.dart test/features/game_board_test.dart docs/superpowers/specs/2026-12-10-sudokuu-design.md
git commit -m "feat: flash completed units and brighten player digits"
```

---

### Task 5: Catatan otomatis selalu aktif dan hapus Cara Bermain

**Files:**
- Modify: `lib/data/models/settings.dart`
- Modify: `lib/state/game_controller.dart`
- Modify: `lib/features/settings/settings_screen.dart`
- Delete: `lib/features/settings/how_to_play_sheet.dart`
- Modify: `test/state/game_controller_test.dart`
- Modify: `test/features/settings_test.dart`
- Modify: `test/data/models_test.dart`
- Modify: `docs/superpowers/specs/2026-12-10-sudokuu-design.md` (§7.5, §7.6, §7.7, §8, §10)

**Interfaces:**
- Removes: `Settings.autoClearNotes` dari field, `copyWith`, `toJson`, `fromJson`, `==`, `hashCode`.
- Keeps: `Settings({sound, haptics, darkMode, highlightSame})`.
- Changes: `GameController` selalu membersihkan catatan peer pada penempatan benar/Petunjuk.

- [ ] **Step 1: Write failing tests**

```dart
// test/data/models_test.dart
test('legacy autoClearNotes key is ignored and settings still round-trip', () {
  final legacy = Settings.fromJson({'sound': false, 'autoClearNotes': false});
  expect(legacy, const Settings(sound: false));
});

// test/state/game_controller_test.dart — ganti tes auto-clear
test('peer notes are always cleared on a correct placement', () {
  final solution = List<int>.filled(81, 1)
    ..[0] = 5
    ..[1] = 3
    ..[10] = 4;
  final c = GameController(session: fixtureSession(solution: solution));
  c.selectCell(2);
  c.toggleNotesMode();
  c.inputNumber(4);
  c.toggleNotesMode();
  c.selectCell(10);
  c.inputNumber(4);
  expect(c.notesFor(2), isEmpty);
});
```

```dart
// test/features/settings_test.dart
testWidgets('settings no longer offer auto-clear or how-to-play', (tester) async {
  final app = await testApp();
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: app,
      child: const MaterialApp(home: SettingsScreen()),
    ),
  );
  expect(find.text('Hapus Catatan Otomatis'), findsNothing);
  expect(find.text('Cara Bermain Sudoku'), findsNothing);
  expect(find.text('Sorot Angka Sama'), findsOneWidget);
  expect(find.text('Versi Aplikasi'), findsOneWidget);
});
```

Hapus tes `how-to sheet lists the rules` dan import `how_to_play_sheet.dart`.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/data/models_test.dart test/state/game_controller_test.dart test/features/settings_test.dart`
Expected: FAIL — toggle/sheet masih ada dan tes tidak bisa dikompilasi bila field dihapus.

- [ ] **Step 3: Implement removal**

Hapus field dan semua penggunaannya di model; di controller hapus kondisi `if (_settings.autoClearNotes)` dan selalu panggil `_clearPeerNotes`. Hapus baris switch dan baris "Cara Bermain Sudoku" dari `settings_screen.dart`, hapus `_LinkRow` yang tak terpakai, hapus import dan file `how_to_play_sheet.dart`.

- [ ] **Step 4: Run tests**

Run: `flutter analyze` lalu `flutter test test/data/models_test.dart test/state/game_controller_test.dart test/features/settings_test.dart`
Expected: analyze bersih; semua PASS.

- [ ] **Step 5: Update spec and commit**

Perbarui §7.5 (pengaturan tanpa auto-clear), §7.6 (catatan selalu dibersihkan), §7.7 dan §8 (Pengaturan tanpa dua baris itu), §10 (model). Lalu:

```bash
git add lib test docs/superpowers/specs/2026-12-10-sudokuu-design.md
git commit -m "feat: always clear notes and simplify settings"
```

---

### Task 6: Hapus suara saat menekan sel/tombol

**Files:**
- Modify: `lib/services/audio_feedback.dart`
- Delete: `assets/sounds/tap.wav`
- Modify: `test/services/feedback_test.dart`
- Modify: `docs/superpowers/specs/2026-12-10-sudokuu-design.md` (§9)

**Interfaces:**
- Changes: `AppFeedbackService.tap()` hanya memicu getaran ringan; tidak memutar audio.
- Removes: `AppFeedbackService.tapAsset`.

- [ ] **Step 1: Write failing feedback tests**

```dart
test('tap only vibrates and never plays a sound', () async {
  final audio = FakeAudio();
  final haptics = FakeHaptics();
  final service = AppFeedbackService(
    settings: () => const Settings(),
    audio: audio,
    haptics: haptics,
  );
  service.tap();
  await Future<void>.delayed(Duration.zero);
  expect(audio.played, isEmpty);
  expect(haptics.lightCount, 1);
});

test('place, error, and win still play their sounds', () async {
  // panggil place/error/win dan harapkan [place.wav, error.wav, win.wav]
});
```

Perbarui tes aset: `place`, `error`, `win` ada; `tap.wav` tidak ada.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/services/feedback_test.dart`
Expected: FAIL — `tap()` masih memutar `sounds/tap.wav`.

- [ ] **Step 3: Implement**

Hapus `_play(tapAsset)` dari `tap()`, hapus konstanta `tapAsset`, hapus file `assets/sounds/tap.wav` (folder `assets/sounds/` tetap terdaftar di pubspec).

- [ ] **Step 4: Run tests**

Run: `flutter test test/services/feedback_test.dart`
Expected: PASS.

- [ ] **Step 5: Update spec and commit**

Perbarui §9 (tiga WAV: place/error/win; tap hanya getar). Lalu:

```bash
git add lib/services/audio_feedback.dart test/services/feedback_test.dart assets/sounds/tap.wav docs/superpowers/specs/2026-12-10-sudokuu-design.md
git commit -m "feat: silence taps and keep sounds for correct or wrong input"
```

---

### Task 7: Number pad menyembunyikan angka lengkap dan Hapus terkunci

**Files:**
- Modify: `lib/features/game/widgets/number_pad.dart`
- Modify: `lib/features/game/widgets/tools_row.dart`
- Modify: `test/features/game_board_test.dart`
- Modify: `docs/superpowers/specs/2026-12-10-sudokuu-design.md` (§8)

**Interfaces:**
- Consumes: `GameController.isLocked`, `isDigitComplete`, `canEraseSelected` (Task 2).
- Keeps: `NumberPad({required GameController controller})`, `ToolsRow({required GameController controller})`.

- [ ] **Step 1: Write failing widget tests**

Tambahkan import `dart:math`, `package:sudokuu/engine/sudoku_engine.dart`, `package:sudokuu/features/game/widgets/number_pad.dart`, dan `tools_row.dart` di `test/features/game_board_test.dart`.

```dart
testWidgets('a completed digit disappears without moving other keys', (tester) async {
  // A valid solution with one cell of digit 1 still empty and another empty
  // cell of a different digit, so completing the 1s does not win the game.
  final solution = SudokuEngine.generateSolution(Random(4));
  final ones = [
    for (var i = 0; i < 81; i++)
      if (solution[i] == 1) i,
  ];
  final other = solution.indexOf(2);
  final puzzle = List<int>.of(solution)
    ..[ones.last] = 0
    ..[other] = 0;
  final controller = GameController(
    session: fixtureSession(puzzle: puzzle, solution: solution),
  );
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            ToolsRow(controller: controller),
            NumberPad(controller: controller),
          ],
        ),
      ),
    ),
  );
  final before = tester.getCenter(find.byKey(const ValueKey('num-2')));
  controller.selectCell(ones.last);
  controller.inputNumber(1);
  await tester.pump();
  expect(controller.status, GameStatus.playing);
  expect(find.byKey(const ValueKey('num-1')), findsNothing);
  expect(find.byKey(const ValueKey('num-2')), findsOneWidget);
  expect(tester.getCenter(find.byKey(const ValueKey('num-2'))), before);

  controller.toggleNotesMode();
  await tester.pump();
  expect(find.byKey(const ValueKey('num-1')), findsNothing);
});

testWidgets('erase is disabled for a locked correct cell', (tester) async {
  final entries = List<int>.filled(81, 0)..[2] = 1;
  final controller = GameController(
    session: fixtureSession(entries: entries),
  );
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            ToolsRow(controller: controller),
            NumberPad(controller: controller),
          ],
        ),
      ),
    ),
  );
  controller.selectCell(2);
  await tester.pump();
  expect(controller.canEraseSelected, isFalse);
  await tester.tap(find.text('Hapus'));
  await tester.pump();
  expect(controller.entries[2], 1);
  await tester.tap(find.byKey(const ValueKey('num-2')));
  await tester.pump();
  expect(controller.entries[2], 1);
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/features/game_board_test.dart`
Expected: FAIL — `num-1` masih tampil dan Hapus masih aktif.

- [ ] **Step 3: Implement**

Di `NumberPad`, hitung `enabled` dengan `!controller.isLocked(selected)`; untuk setiap angka, jika `controller.isDigitComplete(n)` render `Expanded(child: SizedBox(height: keyHeight))` (tetap memakai padding kiri yang sama) tanpa Material/InkWell/teks. Di `ToolsRow`, `onTap: playing && controller.canEraseSelected ? controller.erase : null` dan `dimmed: !controller.canEraseSelected`.

- [ ] **Step 4: Run tests**

Run: `flutter test test/features/game_board_test.dart`
Expected: PASS.

- [ ] **Step 5: Update spec and commit**

Perbarui §8 Permainan (number pad menyembunyikan angka lengkap; Hapus nonaktif pada sel terkunci). Lalu:

```bash
git add lib/features/game/widgets test/features/game_board_test.dart docs/superpowers/specs/2026-12-10-sudokuu-design.md
git commit -m "feat: hide finished digits and lock erase on correct cells"
```

---

### Task 8: Verifikasi penuh, pemasangan di HP, dan konsistensi spec

**Files:**
- Modify: `docs/superpowers/specs/2026-12-10-sudokuu-design.md` (pemeriksaan akhir)
- Modify: `.superpowers/sdd/2026-12-10-sudokuu/progress.md` (catatan hasil, git-ignored)

**Interfaces:**
- Consumes: seluruh task 1–7.

- [ ] **Step 1: Run static analysis and the full test suite**

Run: `flutter analyze` lalu `flutter test`
Expected: `No issues found!` dan seluruh tes hijau (perkiraan 90+ tes).

- [ ] **Step 2: Build the debug APK**

Run: `flutter build apk --debug`
Expected: `Built build\app\outputs\flutter-apk\app-debug.apk`.

- [ ] **Step 3: Install on the phone**

Run: `adb devices -l`; bila perangkat `192.168.1.14:41491` tidak ada, minta pemilik mengaktifkan wireless debugging dan sambungkan ulang dengan `adb connect <IP>:<port>`. Lalu `adb -s <device> install -r build/app/outputs/flutter-apk/app-debug.apk` dan `adb -s <device> shell am start -n com.sudokuu.app/com.sudokuu.app.MainActivity`.

- [ ] **Step 4: Manual checklist on the device**

- [ ] Baris, kolom, dan kotak berkilat biru muda ±1 detik saat selesai, lalu normal.
- [ ] Angka salah ditekan lagi terhapus; angka salah lain berganti dan menambah kesalahan.
- [ ] Angka benar tidak bisa ditimpa atau dihapus; Hapus tampak nonaktif.
- [ ] Angka yang lengkap hilang dari number pad tanpa menggeser tombol lain.
- [ ] Tidak ada suara saat memilih sel/menekan Catatan; suara benar/salah/menang tetap.
- [ ] Angka pemain terlihat biru jelas di mode terang dan gelap.
- [ ] Stage baru terasa lebih mudah; jumlah angka awal sesuai label kesulitan.
- [ ] Pengaturan tidak lagi memuat "Hapus Catatan Otomatis" dan "Cara Bermain Sudoku"; catatan peer tetap terhapus otomatis.
- [ ] Sesi lama masih bisa dilanjutkan tanpa crash.

- [ ] **Step 5: Final spec consistency pass and commit**

Baca ulang section 7.2, 7.5, 7.6, 7.7, 7.10, 8, 9, 10, 11 dan pastikan tidak ada teks lama yang bertentangan (mis. auto-clear toggle, 4 WAV, "angka pemain cobalt", larangan menimpa angka). Perbaiki, lalu:

```bash
git add docs/superpowers/specs/2026-12-10-sudokuu-design.md
git commit -m "docs: align the design spec with the 2026-12-14 revisions"
```

- [ ] **Step 6: Report**

Laporkan hasil analyze/tes, path APK, perangkat yang dipasang, dan catatan manual checklist yang gagal (bila ada).
