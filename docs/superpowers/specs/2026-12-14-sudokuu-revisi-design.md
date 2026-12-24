# Sudokuu — Desain Revisi 2026-12-14

## 1. Intent dan alasan

Setelah mencoba APK di HP, pemilik produk mengajukan delapan revisi pengalaman bermain. Tujuannya: permainan terasa lebih lancar dan pemaaf saat bermain di ponsel, lebih jelas membedakan angka pemain dari angka bawaan, dan lebih mudah diselesaikan tanpa menambah jumlah angka awal. Tidak ada perubahan pada struktur 10.000 level × 30 stage, poin, piala, atau mode offline.

## 2. Lingkup revisi

1. Kilat biru muda 1 detik saat satu baris, kolom, atau kotak 3×3 selesai benar.
2. Menekan lagi angka yang salah di sel yang sama menghapus angka itu (tanpa kesalahan tambahan).
3. Tombol angka hilang dari number pad saat kesembilan angka itu sudah terpasang benar.
4. Suara hanya untuk input benar, input salah, menang, dan kalah; tidak ada suara saat memilih sel/tombol.
5. Angka yang sudah benar terkunci: tidak bisa ditimpa angka lain dan tidak bisa dihapus tombol Hapus.
6. Puzzle lebih mudah ditebak dengan jumlah angka awal yang sama: generator memilih kandidat dengan jalan penyelesaian logika dasar terbaik (Cara A).
7. Angka pemain memakai biru yang lebih cerah dan mencolok, tetap berbeda dari angka bawaan dan angka salah.
8. Pengaturan: "Hapus Catatan Otomatis" dihapus (selalu aktif); "Cara Bermain Sudoku" beserta sheet-nya dihapus.

## 3. Non-goals

- Tidak menambah jumlah angka awal, mengubah bobot kesulitan stage (Sedang 20% / Sulit 40% / Ahli 40%), poin, atau piala.
- Tidak mengubah penyimpanan sesi, alur menang/kalah, atau navigasi level.
- Tidak menambah aset suara baru pada revisi ini; satu aset suara tekan justru dihapus. Suara kalah ditambahkan kemudian di v1.2.6.
- Tidak mengubah sesi tersimpan yang sedang berjalan (puzzle, pilihan, timer tetap).

## 4. Pendekatan poin 6

Tiga cara dipertimbangkan:

- **A — Nilai jalan penyelesaian logika dasar (dipilih).** Jumlah angka awal tetap. Generator menilai setiap kandidat dengan solver yang hanya memakai *naked single* dan *hidden single*, lalu memilih kandidat dengan skor tertinggi (paling banyak sel kosong bisa diisi tanpa menebak). Kelebihan: kesulitan benar-benar turun, label kesulitan tetap mengikuti undian. Kekurangan: waktu pembuatan puzzle naik karena beberapa kandidat dinilai.
- **B — Sebaran angka lebih merata.** Angka awal disebar agar setiap baris/kolom/kotak terisi. Kelebihan: murah dan mudah dipindai. Kekurangan: tidak menjamin jalan logikanya lebih mudah; hanya visual.
- **A+B.** Paling ramah, tetapi menambah aturan yang tidak diminta dan biaya pembuatan.

Cara A dipilih pemilik produk. Tidak ada aturan sebaran tambahan.

### 4.1 Solver logika dasar

- Modul baru `lib/engine/logical_solver.dart`: `int basicLogicSolvedCount(List<int> givens, List<int> solution)`.
- Mengisi berulang: semua *naked single* (sel kosong dengan satu kandidat), lalu semua *hidden single* (satu angka hanya punya satu tempat di satu unit), sampai tidak ada kemajuan.
- Hasil: jumlah sel kosong yang berhasil diisi. Papan yang selesai penuh dengan teknik ini mendapat skor maksimum (`81 - jumlah angka awal`).
- Deterministik: urutan sel/angka tetap, tidak memakai waktu.

### 4.2 Pemilihan kandidat

- `PuzzleGenerator.generate` tetap memakai sampai 12 percobaan deterministik dan aturan keunikan solusi yang sudah ada.
- Setiap kandidat yang masuk rentang angka awal diberi skor `basicLogicSolvedCount`. Kandidat dengan skor tertinggi dipilih; jika seri, kandidat yang lebih awal dipilih.
- Berhenti lebih awal bila ada kandidat berskor maksimum (seluruh papan selesai dengan logika dasar).
- Bila tidak ada kandidat dalam rentang (kasus langka), fallback lama tetap berlaku: puzzle unik dengan angka awal paling sedikit.
- Label kesulitan tetap dari undian `(level, stage)`, bukan dari skor.
- Batas kinerja: tetap tanpa pemotongan berbasis jam. Sebelum rilis, ukur waktu terburuk; bila melebihi target < 8 detik, jumlah percobaan tetap diturunkan ke angka pasti (deterministik) yang memenuhi target dan dicatat di spec.

## 5. Detail perilaku

### 5.1 Kilat unit selesai (poin 1)

- `GameController` melacak `flashCells` (`Set<int>`) dan `flashEvent` (`int`) yang bertambah setiap ada unit baru selesai.
- Dipicu oleh setiap penempatan benar (input maupun Petunjuk). Unit yang diperiksa hanya baris, kolom, dan kotak dari sel yang baru diisi; unit dianggap selesai bila kesembilan selnya sama dengan solusi. Unit yang sudah selesai sejak awal tidak berkedip.
- Bila satu penempatan menyelesaikan beberapa unit sekaligus, semua sel unit tersebut ikut berkedip.
- `SudokuBoard` menjadi stateful: mendengar `flashEvent`, lalu menjalankan animasi 1 detik (naik 100 ms, tahan, turun 150 ms). Latar kilat menimpa sorotan pilihan/peer/angka sama; setelah 1 detik kembali ke tampilan normal. Mengetuk sel saat kilat berlangsung tetap berfungsi dan memilih sel.
- Warna baru di `AppColors`: `flashContainer` (`#D6E4FF` terang, `#1E3A5F` gelap). Teks saat kilat: angka bawaan `onSurface`, angka pemain `playerDigit`.
- Kilat tidak disimpan ke sesi.

### 5.2 Angka salah ditekan lagi (poin 2)

- Mode normal, sel berisi angka salah yang sama dengan tombol: sel dikosongkan, tanpa menambah kesalahan, tanpa suara.
- Angka salah berbeda tetap mengganti angka dan menambah satu kesalahan.
- Menaruh lagi angka salah yang sudah dihapus dihitung sebagai kesalahan baru (perilaku lama: satu kesalahan per penempatan).

### 5.3 Kunci angka benar (poin 5)

- `isLocked(index)` = sel bawaan, atau sel berisi angka yang sama dengan solusi.
- `inputNumber` mengabaikan sel terkunci. Tombol Hapus tidak menghapus sel terkunci.
- Number pad tampil nonaktif saat sel terkunci dipilih. Sel terkunci tetap bisa dipilih untuk melihat sorotan.
- Petunjuk hanya mengisi sel kosong, sehingga tidak melanggar aturan ini.

### 5.4 Number pad menyembunyikan angka lengkap (poin 3)

- `isDigitComplete(d)` = kesembilan sel solusi untuk angka `d` sudah berisi `d` di papan (termasuk angka bawaan dan hasil Petunjuk).
- Tombol angka yang lengkap dirender sebagai slot kosong tanpa Material/InkWell/teks; lebar slot dipertahankan agar posisi tombol lain tidak bergeser. Berlaku juga saat mode Catatan.
- Angka salah tidak mungkin membuat `isDigitComplete` bernilai benar karena selalu ada satu sel solusi yang belum terisi angka itu.

### 5.5 Suara (poin 4)

- `AppFeedbackService.tap()` hanya memicu getaran ringan (bila Getar Sentuhan aktif), tidak memutar suara. `tapAsset` dan `assets/sounds/tap.wav` dihapus.
- Suara tetap untuk input benar (`place`), input salah (`error`), menang (`win`), dan kalah (`lose` ditambahkan di v1.2.6). Getar tetap: ringan saat memilih/menandai, sedang saat salah, kuat saat menang; suara kalah tidak menambah getar.
- Tidak ada tombol lain yang memutar suara.

### 5.6 Warna angka pemain (poin 7)

- `AppColors.playerDigit`: `#2563EB` (terang) dan `#8AB4F8` (gelap).
- Angka bawaan tetap `onSurface` (charcoal/terang). Angka salah tetap `error` dengan latar `errorContainer`. Sel terpilih tetap cobalt dengan teks putih. Saat kilat, angka pemain memakai `playerDigit` di atas `flashContainer`.
- Perbedaan angka bawaan vs pemain tidak hanya mengandalkan warna: pemain biru cerah, bawaan netral gelap/terang; angka salah punya latar merah muda. Aman untuk buta warna merah-hijau.

### 5.7 Catatan otomatis selalu aktif (poin 8)

- Field `autoClearNotes` dihapus dari model `Settings` (termasuk `copyWith`, JSON, `==`, `hashCode`). Kunci lama `autoClearNotes` pada data tersimpan diabaikan; perilaku selalu aktif.
- `GameController` selalu membersihkan catatan peer saat angka benar ditaruh atau Petunjuk mengisi sel.
- Baris switch "Hapus Catatan Otomatis" dihapus dari layar Pengaturan.

### 5.8 Hapus "Cara Bermain Sudoku" (poin 8)

- Baris "Cara Bermain Sudoku" dan `_LinkRow` dihapus dari `settings_screen.dart`.
- `lib/features/settings/how_to_play_sheet.dart` dihapus beserta tesnya.
- Grup "Tentang Sudokuu" hanya berisi "Versi Aplikasi".

## 6. Perubahan data dan kompatibilitas

- `Settings` kehilangan satu field; JSON lama tetap terbaca (kunci tak dikenal diabaikan). Tidak ada migrasi lain.
- `GameSession` tidak berubah. Sesi lama tetap memakai puzzle lama; aturan baru (kunci sel benar, kilat, number pad) langsung berlaku saat dilanjutkan.
- `GameController` tidak menyimpan `flashCells`/`flashEvent` ke sesi.
- Tidak ada perubahan skema progres.

## 7. Berkas utama yang tersentuh

- Generator: `lib/engine/logical_solver.dart` (baru), `lib/engine/puzzle_generator.dart`.
- Aturan dan state: `lib/state/game_controller.dart`, `lib/data/models/settings.dart`.
- Tampilan: `lib/features/game/widgets/sudoku_board.dart`, `number_pad.dart`, `tools_row.dart`, `lib/core/app_colors.dart`, `lib/core/app_theme.dart`, `lib/features/settings/settings_screen.dart`.
- Suara: `lib/services/audio_feedback.dart`, `lib/core/feedback_service.dart`, `lib/state/game_controller.dart`, `tool/generate_sounds.dart`, hapus `assets/sounds/tap.wav`, tambah `assets/sounds/lose.wav` di v1.2.6.
- Tes: `test/engine/`, `test/state/game_controller_test.dart`, `test/features/game_board_test.dart`, `test/features/settings_test.dart`, `test/services/feedback_test.dart`, `test/app_theme_test.dart`, `test/features/game_finish_test.dart` bila perlu.
- Spec utama `docs/superpowers/specs/2026-12-10-sudokuu-design.md` diperbarui pada bagian 7.2, 7.5, 7.6, 7.7, 7.10, 8, 9, 10, dan 11 agar tidak bertentangan dengan revisi ini.

## 8. Pengujian dan verifikasi

- Solver: papan yang selesai dengan naked/hidden single mendapat skor maksimum; papan yang butuh tebakan mendapat skor lebih rendah; determinisme.
- Generator: rentang angka awal dan keunikan solusi tetap; seed sama menghasilkan puzzle sama setelah pemilihan skor; kandidat terpilih tidak lebih sulit dari kandidat pertama; label kesulitan tetap.
- Controller: menekan angka salah yang sama mengosongkan sel tanpa menambah kesalahan; angka benar tidak bisa ditimpa/dihapus; angka salah lain mengganti dan menambah kesalahan; `isDigitComplete`; `flashCells`/`flashEvent` untuk baris, kolom, kotak, gabungan, dan Petunjuk; catatan peer selalu dibersihkan.
- Widget: tombol angka lengkap hilang tanpa menggeser tombol lain; kilat 1 detik dan kembali normal; number pad/Hapus nonaktif pada sel terkunci; Pengaturan tidak lagi memuat "Hapus Catatan Otomatis" dan "Cara Bermain Sudoku".
- Tema: `playerDigit` dan `flashContainer` tersedia di tema terang dan gelap.
- Umpan balik: `tap()` tidak memutar audio tetapi tetap bergetar; suara place/error/win/lose tetap; aset tap dihapus.
- Akhir: `flutter analyze` bersih, seluruh tes hijau, `flutter build apk --debug`, lalu pasang di HP Infinix X6887 lewat wireless debugging dan uji manual kedelapan poin.
