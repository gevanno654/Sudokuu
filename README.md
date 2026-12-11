# Sudokuu

Sudokuu adalah game Sudoku offline untuk Android dengan 10.000 level dan 30
stage per level. Seluruh permainan berjalan tanpa internet, tanpa iklan, tanpa
akun, dan tanpa pembelian dalam aplikasi.

## Fitur

- **Mode Klasik** — empat tingkat kesulitan: Mudah, Sedang, Sulit, dan Ahli.
- **Mode Level & Stage** — 10.000 level × 30 stage. Kesulitan setiap stage
  dipilih acak (Sedang, Sulit, atau Ahli) sehingga tidak ada stage Mudah.
- **Bantuan bermain** — catatan pensil, hapus, 3 petunjuk per permainan,
  sorot angka sama, dan hapus catatan otomatis.
- **Tiga kesempatan** — kesalahan ketiga mengakhiri permainan; angka salah tetap
  merah sampai diperbaiki.
- **Jeda & simpan** — permainan tersimpan otomatis dan bisa dilanjutkan, baik
  dari mode klasik maupun dari stage.
- **Poin bulanan & piala** — poin dihitung per bulan, dan setiap level yang
  selesai memberi piala: Perunggu (1–10), Perak (11–100), Emas (101–1.000),
  Platinum (1.001–5.000), dan Berlian (5.001–10.000).
- **Pengaturan** — mode gelap, efek suara, getar sentuhan, sorot angka sama, dan
  hapus catatan otomatis.

## Kebutuhan

- Flutter 3.38 atau lebih baru (Dart 3.10+).
- Android SDK dengan perangkat atau emulator Android 5.0+.

## Menjalankan

```powershell
flutter pub get
flutter run
```

## Membangun APK

```powershell
flutter build apk --release
```

APK hasil build ada di `build\app\outputs\flutter-apk\`.

## Cara kerja progres

- Stage hanya bisa dimainkan berurutan; stage berikutnya terbuka setelah stage
  sebelumnya selesai, dan level berikutnya terbuka setelah 30 stage level
  sebelumnya selesai.
- Level yang masih terkunci tetap bisa dilihat lewat slider atau dialog
  "Lompat ke Level", tetapi belum bisa dimainkan.
- Poin stage hanya diberikan sekali per stage; memainkan ulang tidak menambah
  poin. Mode klasik memberi poin setiap kali menang.
- Poin bulanan direset otomatis saat bulan berganti.

## Struktur proyek

```
lib/
  core/       tema, warna, konstanta, formatter, feedback
  data/       model dan repository penyimpanan
  engine/     generator puzzle, pemilih kesulitan, layanan puzzle
  features/   splash, shell, home, levels, game, settings
  services/   audio dan haptic
  state/      AppState dan GameController
  widgets/    komponen bersama (tombol, kartu, badge, logo)
```

Dokumen desain dan rencana implementasi ada di
`docs/superpowers/specs/2026-12-10-sudokuu-design.md` dan
`docs/superpowers/plans/2026-12-10-sudokuu.md`.
