# Sudokuu — Design Document

Tanggal: 10 Desember 2026
Status: menunggu persetujuan

## 1. Intent dan alasan

Membangun game Sudoku Android bernama **Sudokuu** dengan Flutter, tampilan dan fitur mengikuti folder `D:\CodeProject\Sudokuu\DesainUI` (design system *Sudoku Nusantara* + 7 mockup layar). Tujuannya: game sudoku offline yang tenang, rapi, dan terasa "paper-and-ink", dengan progres panjang (10.000 level) dan kesulitan acak per stage.

Pengguna utama: pemain sudoku kasual di Android yang ingin sesi singkat, progres jelas, dan antarmuka Bahasa Indonesia.

## 2. Goals

- 7 layar sesuai mockup: splash, Beranda, pilih kesulitan, Level & Stage, permainan, pengaturan, popup jeda.
- 10.000 level × 30 stage = 300.000 stage. Setiap stage punya tingkat kesulitan acak **Sedang / Sulit / Ahli** (tanpa Mudah), dengan Sulit dan Ahli paling sering muncul.
- Mode klasik dari Beranda: pilih Mudah / Sedang / Sulit / Ahli, lalu main satu puzzle.
- Generator Sudoku offline dengan solusi unik; tidak butuh internet.
- Timer, maksimal 3 kesalahan, catatan pensil, hapus, petunjuk terbatas, sorot angka sama, hapus catatan otomatis.
- Poin bulanan dan piala level; progres, sesi aktif, dan pengaturan tersimpan setelah aplikasi ditutup.
- Mode gelap, getar, dan efek suara mengikuti pengaturan.
- Seluruh copy Bahasa Indonesia, konsisten dengan design system.

## 3. Non-goals

- Tidak ada iklan, pembelian dalam aplikasi, login, atau leaderboard online.
- Tidak ada mode multiplayer, daily challenge, atau event musiman.
- Tidak ada iOS/desktop/web sebagai target rilis (proyek Flutter tetap bisa dijalankan di sana, tetapi hanya Android yang diuji dan di-build).
- Tidak ada editor puzzle atau input kustom.

## 4. Anti-goals

- UI ramai, bayangan berat, glassmorphism, atau warna dekoratif di luar makna (emas hanya untuk piala/poin; merah hanya untuk kesalahan).
- Puzzle yang butuh internet atau memuat lama tanpa umpan balik.
- Kehilangan progres saat aplikasi ditutup atau pindah aplikasi.
- Kesulitan Mudah muncul di mode Level & Stage.

## 5. Constraints

- Flutter SDK: `C:\Users\Gevanno\dev\flutter` (Flutter 3.38.6, Dart 3.10.7).
- Android SDK sudah terpasang di `C:\Users\Gevanno\AppData\Local\Android\Sdk`; Java 17 tersedia.
- Proyek baru di `D:\CodeProject\Sudokuu` (saat ini hanya berisi `DesainUI` dan `docs`).
- Viewport acuan 390 px; layout mobile-first, margin halaman 20 px, ritme spasi 4/8 px.
- Offline penuh: font dan aset dibundel, tanpa panggilan jaringan saat runtime.
- Bahasa aplikasi: Bahasa Indonesia.

## 6. Pendekatan yang dipertimbangkan

1. **Generator runtime deterministik (dipilih).** Puzzle dibuat saat stage dimulai dari seed `(level, stage, versi)`, divalidasi solusi unik, lalu dijalankan di isolate. Cocok untuk 300.000 stage karena tidak menyimpan basis data besar; hasil stage selalu sama saat dibuka lagi.
2. **Basis data puzzle yang dibundel.** Tidak layak: 300.000 puzzle × ~100 byte saja sudah puluhan MB, dan kesulitan acak per stage jadi tidak fleksibel.
3. **Generator runtime non-deterministik.** Ditolak: stage yang sama bisa berubah puzzle saat dilanjutkan, membingungkan dan menyulitkan resume.

Karena hanya pendekatan 1 yang masuk akal pada skala 10.000 level, desain ini memakai pendekatan tersebut.

## 7. Keputusan desain

### 7.1 Struktur progres

- 10.000 level, masing-masing 30 stage, linear.
- Stage 1 level 1 terbuka. Stage berikutnya terbuka setelah stage sebelumnya selesai. Level N+1 terbuka setelah level N selesai (30/30).
- Level yang terkunci tetap bisa dilihat di slider, tetapi stage-nya tidak bisa dimainkan.
- Stage yang sudah selesai bisa dimainkan ulang untuk latihan, tanpa poin tambahan.

### 7.2 Kesulitan acak per stage

- Hanya Sedang, Sulit, Ahli. Tidak ada Mudah.
- Bobot: **Sedang 20%, Sulit 40%, Ahli 40%**.
- Kesulitan ditentukan deterministik dari seed `(level, stage)` sehingga stage yang sama selalu punya kesulitan dan puzzle yang sama.
- Jumlah angka awal: target Sedang 32, Sulit 27, Ahli 23, dengan rentang yang dapat diterima **Sedang 32–36, Sulit 27–31, Ahli 23–26**.
- Generator menghapus sel dari solusi penuh sambil menjaga solusi unik. Bila target belum tercapai, generator mengulang dengan grid solusi baru, maksimal 12 percobaan deterministik. Setiap kandidat yang unik dan masuk rentang dinilai dengan solver logika dasar (*naked single* + *hidden single*): kandidat dengan jumlah sel kosong terbanyak yang bisa diisi tanpa menebak dipilih; bila seri, kandidat yang lebih awal dipakai. Pencarian berhenti lebih awal hanya bila ada kandidat yang seluruh sel kosongnya bisa diisi dengan logika dasar. Label kesulitan selalu mengikuti undian, bukan hasil rating tambahan.
- Bila 12 percobaan habis tanpa hasil dalam rentang, puzzle unik dengan angka awal paling sedikit dipakai dan dicatat sebagai kasus langka. Target performa < 8 detik di perangkat umum; pengukuran debug pada 12 seed per kesulitan menunjukkan waktu maksimum 34 ms (Ahli), sehingga batas 12 percobaan dipertahankan. Tidak ada pemotongan berbasis jam agar stage yang sama selalu menghasilkan puzzle yang sama.
- Mode klasik memakai kesulitan pilihan pemain dengan target dan rentang yang sama, tetapi puzzle acak baru setiap permainan.

### 7.3 Piala

Karena ada 10.000 level, piala bertingkat menurut rentang level:

| Rentang level | Piala |
|---|---|
| 1–10 | Perunggu |
| 11–100 | Perak |
| 101–1.000 | Emas |
| 1.001–5.000 | Platinum |
| 5.001–10.000 | Berlian |

- Satu level selesai (30/30) = satu piala sesuai tingkatnya.
- Badge "X Piala" di Beranda menghitung seluruh piala yang diperoleh.
- Kartu "Koleksi Piala Level" menampilkan level saat ini dan dua level berikutnya (status selesai, berjalan, atau terkunci).

### 7.4 Poin

- Poin per stage selesai (pertama kali) mengikuti kesulitan: Sedang +100, Sulit +180, Ahli +300.
- Mode klasik: menang memberi poin sesuai kesulitan (Mudah +50, Sedang +100, Sulit +180, Ahli +300) setiap kemenangan.
- Poin bulanan direset otomatis saat bulan kalender berganti (zona waktu perangkat).
- Kartu Beranda menampilkan "Poin Bulan Ini" dan nama bulan/tahun berjalan, contoh "Desember 2026".

### 7.5 Sesi dan penyimpanan

- Satu slot sesi aktif, baik mode klasik maupun stage. Disimpan otomatis setiap langkah (papan, catatan, timer, kesalahan, sisa petunjuk, mode, level/stage, kesulitan).
- Timer menyimpan total detik berjalan; tidak bertambah saat aplikasi di latar belakang atau saat popup jeda terbuka.
- Beranda menampilkan kartu "Permainan Tersimpan" bila ada sesi; tombol "Lanjutkan Permainan" membuka sesi itu. Bila tidak ada sesi, kartu menampilkan ajakan "Mulai permainan baru" dan tombol lanjut dinonaktifkan.
- Progres per level disimpan sebagai peta jarang `level → jumlah stage selesai`; total stage selesai dan level tertinggi bisa diturunkan.
- Pengaturan disimpan terpisah: efek suara, getar, mode gelap, sorot angka sama. Catatan otomatis selalu aktif dan tidak bisa dimatikan.

### 7.6 Aturan permainan

- Papan 9×9, blok 3×3. Angka diberikan tidak bisa diubah. Angka yang sudah benar (dari input atau Petunjuk) juga terkunci: tidak bisa ditimpa angka lain dan tidak bisa dihapus tombol Hapus.
- Salah memasukkan angka: sel menampilkan angka merah sementara, kesalahan bertambah, getar/efek suara error bila aktif. Menekan angka salah yang sama sekali lagi menghapus angka itu tanpa menambah kesalahan; mengganti dengan angka salah lain menambah kesalahan. Kesalahan ke-3 mengakhiri sesi, memutar suara kalah setelah suara error, lalu menampilkan lembar "Permainan Berakhir" berisi statistik dan aksi "Coba Lagi" / "Kembali".
- Angka yang kesembilan salinan solusinya sudah terpasang benar hilang dari number pad; slotnya tetap ada agar tombol lain tidak bergeser.
- Baris, kolom, blok 3×3, atau seluruh sembilan salinan sebuah angka yang baru selesai bertransisi ke latar biru gelap `#345DAF` dengan angka putih selama 1 detik (naik 240 ms, tahan, lalu turun 240 ms dengan kurva ease-in-out) dan kembali normal. Kilatan juga muncul saat Petunjuk melengkapi unit atau angka. Baris/kolom/blok diprioritaskan: bila satu langkah melengkapi unit sekaligus angka, hanya unit yang menyala; kilatan angka hanya muncul jika langkah itu tidak melengkapi baris, kolom, maupun blok. Satu langkah dapat menggabungkan maksimal tiga unit (baris, kolom, blok). Bila seluruh papan selesai, semua 81 sel menyala biru gelap. Unit yang sudah lengkap saat sesi dimuat tidak menyala.
- Petunjuk: 3 per sesi. Mengisi sel terpilih (atau sel kosong pertama) dengan angka benar; tidak dihitung sebagai kesalahan.
- Catatan: mode pensil menaruh/menghapus kandidat 1–9 per sel. Menaruh angka biasa menghapus catatan sel itu; angka yang sama juga selalu dihapus dari catatan baris/kolom/blok (tidak ada pengaturan untuk mematikan ini).
- Sorot: sel terpilih disorot cobalt; baris/kolom/blok terkait diberi latar lembut; bila "Sorot Angka Sama" aktif, semua sel bernilai sama ikut disorot.
- Selesai: seluruh sel terisi benar → seluruh papan menyala biru gelap lebih dahulu; lembar kemenangan berisi waktu, kesalahan, poin, dan aksi "Stage Berikutnya" (mode stage) atau "Main Lagi"/"Kembali" (klasik) muncul setelah kilatan utama terlihat (±0,9 detik).
- Jeda: popup jeda menampilkan kesulitan, waktu, kesalahan; aksi "Lanjutkan Permainan" dan "Keluar ke Main Menu" yang langsung keluar ke Beranda. Menekan tombol back Android saat bermain membuka popup jeda terlebih dahulu, bukan langsung keluar ke Beranda atau Level & Stage. Animasi predictive back sistem Android dinonaktifkan agar transisi fade/scale/rise popup jeda tetap konsisten.

### 7.7 Navigasi

- Splash → Beranda setelah ±1,2 detik.
- Beranda dan Level & Stage memakai bottom navigation dua tab: **Beranda** dan **Level & Stage**.
- Beranda: tombol pengaturan (pojok kanan atas), kartu poin, kartu sesi tersimpan, koleksi piala, tombol "Permainan Baru" membuka bottom sheet pilih kesulitan.
- Level & Stage: header + badge poin, slider level (tombol prev/next + tiga dot), grid 30 stage 5×6, tombol aksi lengket di atas bottom navigation.
- Permainan: layar penuh tanpa bottom navigation; tombol jeda, pill poin bulan ini, tombol pengaturan.
- Pengaturan: tombol kembali, tiga grup (Suara & Tampilan, Bantuan Permainan, Tentang Sudokuu), hanya berisi switch dan info versi.
- Semua transisi mengikuti motion design system: 100 ms untuk state, 220 ms masuk, 150 ms keluar.

### 7.8 Siklus sesi dan aksi destruktif

- **Keluar ke Main Menu** dari popup jeda: sesi tetap tersimpan; Beranda menawarkan "Lanjutkan Permainan".
- **Menang**: sesi dihapus dari slot; Beranda kembali ke keadaan kosong. Pada mode stage, "Stage Berikutnya" langsung membuat dan menyimpan sesi stage berikutnya. Pada stage 30, tombol berubah menjadi "Selesai Level" yang kembali ke Level & Stage dan menampilkan perayaan piala; level berikutnya terbuka. Pada level 10.000 stage 30, tombol menjadi "Semua Level Selesai" yang kembali ke Level & Stage.
- **Kalah (kesalahan ke-3)**: suara kalah diputar setelah suara error, lalu sesi dihapus; lembar "Permainan Berakhir" menawarkan "Coba Lagi" (puzzle baru dengan kesulitan sama) dan "Kembali".
- **Memulai permainan baru saat ada sesi aktif**: tampilkan dialog konfirmasi "Ganti permainan tersimpan?" dengan aksi "Batal" dan "Ganti". Bila tidak ada sesi, langsung mulai. Ini satu-satunya dialog tambahan di luar mockup.
- Lembar kemenangan selalu punya tombol secondary "Kembali" agar pemain tidak terjebak.

### 7.9 Navigasi level (10.000 level)

- Tiga dot merepresentasikan level sebelumnya, saat ini, dan berikutnya; di level 1 dan 10.000 dot tepi yang tidak ada disembunyikan.
- Tombol prev/next berpindah satu level. **Tekan lama** prev/next berpindah 10 level.
- Level terkunci tetap bisa dilihat, tetapi aksi main dinonaktifkan.
- Pada level terkunci: tombol aksi dinonaktifkan dengan label "Selesaikan level sebelumnya". Pada level selesai (30/30): tombol secondary menjadi "Main Ulang Level" dan memulai stage 1.

### 7.10 Input, pemuatan, dan pengaturan saat bermain

- Angka salah **tetap tampil merah** sampai diubah atau dihapus; kesalahan dihitung sekali saat angka itu ditaruh. Menekan angka salah yang sama lagi menghapusnya tanpa kesalahan tambahan. Mengganti dengan angka salah lain menambah kesalahan lagi.
- Generator berjalan di isolate. Selama menunggu, tampil overlay ringan berlatar surface dengan logo berdenyut dan teks "Menyiapkan puzzle…"; tidak ada layar kosong. Target waktu tampil < 2 detik pada perangkat umum; overlay tetap memberi umpan balik bila lebih lama.
- Membuka Pengaturan dari layar permainan menjeda timer dan menampilkan layar pengaturan sebagai route; kembali ke papan melanjutkan timer.
- Aplikasi masuk latar belakang otomatis menjeda timer.

## 8. Spesifikasi layar (ringkas)

### Splash
Latar `surface`, logo 3×3 (kotak cobalt dengan petak putih/cobalt/emas berisi 9, 4, 1, 7, 3), judul "Sudokuu" display-lg-mobile. Auto lanjut.

### Beranda
Header logo kecil + "Sudokuu" + tombol pengaturan. Kartu Poin Bulan Ini (angka mono besar, badge piala emas, bulan berjalan). Kartu sesi tersimpan (label mode, judul, kesulitan, timer, tombol primary "Lanjutkan Permainan", secondary "Permainan Baru"). Seksi "Koleksi Piala Level" berisi 3 kartu level. Bottom nav.

### Pilih Kesulitan (bottom sheet)
Scrim gelap 45%, sheet sudut 24 px. Judul "Pilih Kesulitan", subjudul "Mulai permainan klasik baru", tombol tutup. Empat opsi kartu: Mudah (eco, 38 angka, +50), Sedang (bolt, 32, +100), Sulit (local_fire_department, 27, +180), Ahli (psychology, 23, +300). Opsi terakhir dipilih diberi border cobalt.

### Level & Stage
Header sama. Judul "Level & Stage", subjudul "Kesulitan Acak · 30 Stage per Level", badge poin. Kartu slider level: tombol prev/next, kotak piala/lock, "Level N", progres "x/30", subjudul "Piala <tingkat> · Stage 30" atau "Piala <tingkat> · Terkunci". Tiga dot. Grid 30 stage: selesai (hijau lembut), aktif (cobalt), terkunci (abu). Aksi: "Lanjutkan Permainan (Stage N)" bila ada sesi aktif di level itu, selalu ada "Mulai Permainan Baru" (primary bila tidak ada sesi). Bottom nav.

### Permainan
Top bar: jeda, pill "X Poin Bulan Ini", pengaturan. Strip status 3 kolom: Kesulitan, Kesalahan (merah, "n / 3"), Waktu (mono). Papan hampir selebar layar, border luar 2 px, garis blok 2 px, garis sel 1 px, sudut 12 px. Angka given charcoal, angka pemain biru terang `#2563EB` (mode gelap `#8AB4F8`) agar mudah dibedakan dari given dan dari merah kesalahan; sel kosong terpilih cobalt dengan teks putih, sel terpilih yang sudah berisi angka memakai latar biru lembut dengan garis tipis agar tetap menyatu, sel terkait surface-low, angka sama secondary-container. Angka yang baru diinput muncul dengan fade singkat tanpa pop/scale. Baris, kolom, blok 3×3, atau kesembilan salinan sebuah angka yang baru selesai bertransisi ke latar biru gelap `#345DAF` dengan angka putih selama 1 detik (naik 240 ms, tahan, turun 240 ms) lalu kembali normal. Baris/kolom/blok diprioritaskan; kilatan angka hanya muncul bila tidak ada unit yang selesai, dan kombinasi unit dapat mencakup baris, kolom, serta blok sekaligus (maksimal tiga unit). Saat seluruh papan selesai, semua sel menyala biru gelap dan lembar kemenangan menunggu kilatan selesai. Footer: tiga alat (Hapus, Catatan dengan badge ON/OFF, Petunjuk dengan sisa), number pad 9 tombol yang menyembunyikan angka yang sudah lengkap tanpa menggeser tombol lain; Hapus nonaktif saat sel terpilih terkunci.

### Pengaturan
Header kembali + "Pengaturan". Grup Suara & Tampilan: Efek Suara, Getar Sentuhan, Mode Gelap (switch). Grup Bantuan Permainan: Sorot Angka Sama (switch, dengan deskripsi). Grup Tentang: Versi Aplikasi v1.0.0. Semua baris dalam kartu putih bergaris tipis, pemisah 1 px.

### Popup Jeda
Scrim 45%, kartu tengah sudut 24 px. Ikon pause dalam lingkaran secondary-container. Judul "Permainan Dijeda", subjudul "Waktu dihentikan sementara". Ringkasan 3 kolom (Kesulitan, Waktu, Kesalahan). Tombol primary "Lanjutkan Permainan", tombol keluar bergaris merah "Keluar ke Main Menu".

### Lembar tambahan (tidak ada mockup, mengikuti gaya yang sama)
- **Kemenangan**: ikon piala, "Stage Selesai!" / "Permainan Selesai!", statistik waktu/kesalahan/poin, tombol primary lanjut ("Stage Berikutnya" / "Selesai Level" / "Main Lagi") dan secondary "Kembali". Lembar muncul setelah kilatan papan selesai agar transisi biru gelap terlihat lebih dahulu.
- **Permainan Berakhir**: ikon hati/kesalahan, statistik, tombol "Coba Lagi" dan "Kembali".
- **Konfirmasi keluar** dari popup jeda.

## 9. Arsitektur teknis

- **Struktur folder**: `lib/core` (tema, warna, tipografi, konstanta, utilitas), `lib/data` (model, repository SharedPreferences), `lib/engine` (generator, solver, validator, penentu kesulitan), `lib/features/splash|home|levels|game|settings` (layar + widget), `lib/widgets` (komponen bersama: tombol, kartu, badge, logo).
- **State management**: `ChangeNotifier` + `provider` (satu `AppState` untuk progres/pengaturan/sesi, satu `GameController` per sesi). Tidak memakai paket berat.
- **Penyimpanan**: `shared_preferences` + JSON. Tidak perlu database.
- **Generator**: backtracking teracak untuk solusi penuh; penghapusan sel dengan pengecekan solusi unik (penghitung solusi berhenti di 2). Dijalankan di isolate via `Isolate.run`, dengan batas 12 percobaan deterministik dan fallback. Seed dari `level * 1000 + stage`.
- **Font**: Mulish (600/700/800), Instrument Sans (400/500/600/700), Source Code Pro (600/700) dibundel di `assets/fonts` dan didaftarkan di `pubspec.yaml`.
- **Suara**: 4 WAV pendek yang dibuat sendiri (taruh angka benar, salah, menang, kalah) di `assets/sounds`, diputar dengan `audioplayers`; hanya bila pengaturan suara aktif. Menekan sel/tombol tidak memutar suara, hanya getar ringan bila getar aktif. Suara kalah tidak menambah getaran karena input salah yang memicunya sudah bergetar sedang.
- **Getar**: `HapticFeedback` (light untuk pilih, medium untuk salah, heavy untuk menang), hanya bila pengaturan getar aktif.
- **Tema**: `ThemeData` terang dan gelap memakai palet lengkap dari design system; warna semantik (gold, success, playerDigit, flashContainer) diekspos lewat `ThemeExtension`.
- **Ikon**: Material Icons bawaan Flutter yang paling dekat dengan Material Symbols pada mockup.
- **Android**: applicationId `com.sudokuu.app`, minSdk default Flutter, target SDK mengikuti Flutter; orientasi portrait; nama aplikasi "Sudokuu".

## 10. Model data

```
Settings { sound, haptics, darkMode, highlightSame }
Progress { monthlyPoints, pointsMonth ("2026-12"), levelCompleted: Map<int,int>, }
Session  { mode (classic|stage), level, stage, difficulty, puzzle (81 char),
           solution (81 char), entries (81 char), notes (81 × bitmask),
           elapsedSeconds, mistakes, hintsLeft, updatedAt }
```

- `entries` menyimpan angka pemain; 0 = kosong.
- `notes` menyimpan bitmask 9 bit per sel.
- Poin bulanan direset bila `pointsMonth` ≠ bulan berjalan.

## 11. Pengujian dan verifikasi

- Unit test engine: solver menyelesaikan puzzle valid; generator menghasilkan solusi unik; jumlah angka awal berada dalam rentang kesulitannya; determinisme seed; distribusi kesulitan 20/40/40 dalam toleransi statistik; tidak pernah Mudah; solver logika dasar menghitung sel yang bisa diisi tanpa menebak; pemilihan kandidat memilih skor termudah dan deterministik.
- Unit test aturan: validasi baris/kolom/blok, deteksi selesai, penghitungan kesalahan, pembersihan catatan peer otomatis, aturan angka salah berulang dan sel terkunci, kilat unit selesai, hadiah poin sekali per stage, reset poin bulanan, tingkat piala per rentang level.
- Widget test: splash → Beranda, pilih kesulitan membuka sheet, grid 30 stage, papan 9×9 merender 81 sel, pengaturan mengubah tema.
- Build: `flutter analyze` bersih, `flutter test` lulus, `flutter build apk --debug` sukses. Bila emulator tersedia, jalankan smoke test manual.
- Kriteria selesai: seluruh fitur di bagian 7 berjalan di APK debug, tanpa error analyze, dan tampilan mengikuti mockup pada viewport 390 px.

## 12. Yang diserahkan ke builder

- Detail animasi mikro (skala tombol, transisi sel) selama mengikuti durasi/easing design system.
- Tata letak internal lembar kemenangan/kalah selama konsisten dengan komponen yang ada.
- Optimasi performa generator (jumlah percobaan, struktur solver) selama target angka awal dan solusi unik terpenuhi.
- Penamaan file/kelas dan pemecahan widget.
- Pembuatan aset suara sederhana.
- Penyesuaian kecil agar teks Indonesia muat di viewport 390 px.
