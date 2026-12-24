# Audit Fitur

Diperiksa pada 25 Desember 2026 dengan membaca kode, menjalankan test, dan mencoba
di HP Android 16. Arti status ada di [LAPORAN_PROGRES.md](LAPORAN_PROGRES.md).

| No | Bagian | Status |
|---|---|---|
| 1 | Struktur dan arsitektur | SELESAI |
| 2 | Navigator dan objek model | SELESAI |
| 3 | Provider dan ChangeNotifier | SELESAI |
| 4 | CRUD kebiasaan | SELESAI |
| 5 | Streak | SELESAI |
| 6 | Statistik mingguan | SELESAI |
| 7 | SharedPreferences | SELESAI |
| 8 | SQLite | SELESAI |
| 9 | Offline-first | SELESAI |
| 10 | REST API | SELESAI |
| 11 | Firebase Authentication | SELESAI |
| 12 | Cloud Firestore | SELESAI |
| 13 | Security Rules | SELESAI |
| 14 | FCM dan pengingat | SELESAI, dengan satu hal PERLU VERIFIKASI |
| 15 | Unit test | SELESAI |
| 16 | Widget test | SELESAI |
| 17 | Integration test | SELESAI |
| 18 | Debugging dan performa | SELESAI |

## 1. Struktur dan arsitektur

- Halaman hanya memakai state. State memakai `services` dan `storage`.
- SQLite hanya diakses `DatabaseHelper`, Firestore hanya `CloudService`, dan
  Authentication hanya `AuthService`.
- Layanan diterima lewat constructor, jadi bisa diganti tiruan saat test.
- File terbesar `database_helper.dart`, 285 baris.

Catatan: `HabitCard` dan `HabitList` di folder `widgets` membuka halaman. Ini
sederhana dan masih bisa diterima untuk ukuran proyek ini.

## 2. Navigator dan objek model

- `HabitCard` mengirim objek `Habit` ke `HabitDetailPage(habit: habit)`, lalu
  detail mengirimnya ke `HabitFormPage(habit: current)`.
- Detail membaca data terbaru lewat `findById`, jadi hasil edit langsung tampil.
- Bukti: test "detail menerima kebiasaan dan bisa mengeditnya" dan "empat menu
  bawah membuka halamannya".

## 3. Provider dan ChangeNotifier

- Tiga `ChangeNotifier`, dipasang lewat `MultiProvider` di `main.dart`.
- `watch`, `select`, `read`, dan `Consumer` semuanya dipakai.
- Daftar kebiasaan dibungkus `List.unmodifiable`.
- Bukti: "daftar kebiasaan tidak bisa diubah langsung dari luar".

## 4. CRUD kebiasaan

- Urutannya tulis ke SQLite, baca ulang, lalu kirim ke server.
- Hapus meminta konfirmasi. Nama wajib diisi, target 1 sampai 7.
- Bukti: `habit_state_test.dart`, `habit_pages_test.dart`, dan tambah serta hapus
  di HP.
- **Temuan:** gagal mencentang atau menghapus tidak memberi pesan. Diperbaiki
  dengan `saveOrWarn`.

## 5. Streak

- `countStreak` menghitung mundur per tanggal dari hari ini. Bila hari ini belum
  dicentang, hitungan mulai dari kemarin.
- Streak dihitung per hari dan tidak bergantung pada target mingguan.
- Bukti: 5 test `countStreak`, termasuk hari terlewat dan pergantian tahun, serta
  1 test `longestStreak`.
- **Temuan:** tampilan tidak berganti hari pada tengah malam selama aplikasi terus
  dibuka. Diperbaiki dengan `Timer` di `MainPage`.

## 6. Statistik mingguan

- Beranda, Kebiasaan, Statistik, dan Profil membaca sumber yang sama, yaitu
  `HabitState`.
- Minggu dihitung dari Senin sampai Minggu lewat `weekOf`.
- Bukti: "centang di Beranda mengubah ringkasan dan statistik" dan "doneThisWeek
  tidak menghitung minggu lalu". Di HP, Statistik dan Profil sama-sama
  menunjukkan 8 centang.

## 7. SharedPreferences

- `SettingsStorage` menyimpan `theme_mode`, `reminder_on`, `last_email`, dan
  `last_quote`.
- Bukti: "tema dan email terbaca lagi setelah aplikasi dibuka ulang".

## 8. SQLite

- Dua tabel, CRUD dengan parameter `?`, transaksi, dan `onUpgrade`.
- Bukti: 6 test di `database_helper_test.dart` memakai SQLite sungguhan, termasuk
  perpindahan dari versi 1.

## 9. Offline-first

- Bukti otomatis: `sync_service_test.dart` memakai SQLite sungguhan dan server
  tiruan yang bisa dibuat offline.
- Bukti di HP: mode pesawat dengan Firebase asli. Hasilnya di
  [LAPORAN_PROGRES.md](LAPORAN_PROGRES.md) bagian 13.
- **Temuan:** sinkronisasi yang gagal tidak dicoba lagi saat aplikasi dibuka
  kembali. Diperbaiki di `HabitState.refreshToday`.

## 10. REST API

- GET dan POST di `ApiService`, dengan timeout dan `ApiException`.
- Loading, error, kosong, dan berhasil ditangani `FutureBuilder`.
- Bukti: 6 unit test dan 5 widget test, serta status 200 dan 201 di HP.
- Batasan: server POST adalah server latihan dan tidak menyimpan data.

## 11. Firebase Authentication

- Daftar, masuk, keluar, dan sesi tetap aktif lewat `AuthGate`.
- Bukti: pendaftaran di Firebase asli. Keluar, sandi salah, dan masuk lagi dites di
  HP memakai emulator Firebase, bukan server asli.
- Belum ada fitur lupa kata sandi.

## 12. Cloud Firestore

- Data dipisahkan per `uid` dan dibaca realtime dengan `snapshots()`.
- Bukti: tambah, centang, dan hapus tersinkron ke Firebase asli. Username dan umur
  tetap ada setelah aplikasi dibuka ulang, tanpa penolakan dari server.

## 13. Security Rules

- Akses dibatasi per `uid` dan isi datanya diperiksa.
- Bukti: 25 dari 25 kasus `tool/test_rules.js` lulus di emulator. Isi aturan di
  server sudah dicocokkan dengan `firestore.rules`.
- Rules Playground: pemilik diizinkan, akun lain dan tanpa login ditolak
  ([foto](bukti/rules_playground.png)).

## 14. FCM dan pengingat

- FCM diterima saat aplikasi dibuka, di belakang layar, dan ditutup.
- Pengingat muncul tepat waktu saat offline dan aplikasi mati.
- Saklar pengingat memasang dan menghapus alarm Android, serta mengikuti izin
  notifikasi.
- **Temuan:** kebiasaan yang sudah dicentang tetap diingatkan. Diperbaiki dan
  dibuktikan lewat jadwal alarm di HP.
- **PERLU VERIFIKASI:** pengingat setelah HP di-restart. Di HP Xiaomi, "Mulai
  otomatis" harus dinyalakan.

## 15. Unit test

53 test di 9 file. Syarat minimal 8.

**Temuan:** satu test sinkronisasi bergantung pada waktu tunggu tetap. Sekarang
menunggu sampai datanya siap, dan lulus dua kali berturut-turut saat laptop sibuk.

## 16. Widget test

47 test di 8 file. Syarat minimal 4.

## 17. Integration test

Satu alur di HP: daftar, tambah, centang, buka ulang, lalu keluar. SQLite dan
sinkronisasinya sungguhan, sedangkan akun dan servernya tiruan.

## 18. Debugging dan performa

Diukur pada Tahap 6, sebelum perubahan Profil dan audit:

| Panel | Temuan |
|---|---|
| Inspector | Kartu ringkasan memakai `Expanded` dan tidak meluber |
| Performance | 2 dari 280 frame di atas 16 ms, saat halaman pertama kali dibuka |
| Memory | Kembali ke sekitar 14 MB setelah GC |
| Network | GET 200 dan POST 201 |

Rincian dan fotonya di [TAHAP_6.md](TAHAP_6.md).
