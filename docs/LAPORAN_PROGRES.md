# Laporan Progres StreakUp

Kondisi proyek per **25 Desember 2026**, setelah audit. Laporan ini ditulis untuk
reviewer yang tidak bisa membuka laptop atau HP penguji.

**Arti status**

| Status | Arti |
|---|---|
| SELESAI | Implementasi ada dan pengujiannya berhasil |
| SEBAGIAN | Baru sebagian yang ada |
| BELUM | Belum dibuat |
| PERLU VERIFIKASI | Belum bisa dibuktikan |

**Yang perlu diketahui reviewer lebih dulu**

- Semua syarat teknis fitur sudah berjalan, dan APK akhir sudah dites di HP. Video demo
  dan laporan juga sudah jadi.
- Kode yang dijelaskan di sini ada di branch `v2` di GitHub, mulai commit
  `e874a2e`.
- Data pada test otomatis adalah tiruan. Tes di HP memakai Firebase asli, kecuali
  disebut lain.

## 1. Identitas proyek

| Bagian | Isi |
|---|---|
| Nama aplikasi | StreakUp |
| Jenis | Habit tracker (Soal F: KebiasaanKu) |
| Mata kuliah | Pemrograman Mobile |
| Platform | Android |
| Application ID | `com.kebiasaanku.app` |
| Versi | 1.0.1 (versionCode 2) |
| Framework | Flutter 3.47.4, Dart 3.13 |
| Editor | Visual Studio Code |
| Repository | https://github.com/dynn133/StreakUp, branch `v2` |

## 2. Identitas anggota

| Nama | NIM | Program studi |
|---|---|---|
| Syafaruddin | 241011008 | Ilmu Komputer |
| Zahrah Firdauzi | 241011040 | Ilmu Komputer |

Pembagian tanggung jawab:

| Syafaruddin | Zahrah Firdauzi |
|---|---|
| Model dan SQLite | Tema, ikon, dan navigasi |
| Offline-first dan sinkronisasi | REST API kutipan |
| Authentication, Firestore, dan Security Rules | SharedPreferences dan halaman Profil |
| Halaman Kebiasaan, Detail, dan form | Halaman Login, Daftar, Beranda, dan Statistik |
| Unit test dan uji Security Rules | Widget test dan integration test |
| Keystore, build, dan rilis | FCM, pengingat, dan bahan presentasi |

Setiap anggota bertanggung jawab memahami dan menjelaskan bagiannya.

Sampai commit `664b683`, Git berisi 22 commit: 21 atas nama Syafaruddin dan 1 atas nama akun
`dynn13`. Belum ada commit atas nama Zahrah.

## 3. Deskripsi aplikasi

StreakUp membantu mahasiswa membangun kebiasaan. Pengguna membuat kebiasaan
dengan target per minggu dan jam pengingat, mencentangnya setiap hari, lalu
melihat streak dan statistiknya. Aplikasi tetap bisa dipakai tanpa internet.

Ada 9 halaman: Login, Daftar, empat tab (Beranda, Kebiasaan, Statistik, Profil),
Detail, form kebiasaan, dan Kirim kutipan.
Tampilannya memakai Material Design 3 dengan warna teal, mode terang dan gelap.

## 4. Fitur yang sudah selesai

Rincian buktinya ada di [AUDIT_FITUR.md](AUDIT_FITUR.md).

| Fitur | Bukti utama | Status |
|---|---|---|
| Navigasi dan pengiriman objek model | `HabitCard` mengirim `Habit` ke `HabitDetailPage` | SELESAI |
| Provider dan ChangeNotifier | `AccountState`, `HabitState`, `SettingsState` | SELESAI |
| CRUD kebiasaan | `HabitState.add`, `update`, `delete` | SELESAI |
| Centang harian | `HabitState.toggle` | SELESAI |
| Streak | `countStreak`, `longestStreak` | SELESAI |
| Statistik mingguan | `StatisticsPage`, `weekOf` | SELESAI |
| SharedPreferences | `SettingsStorage` | SELESAI |
| SQLite | `DatabaseHelper`, 2 tabel | SELESAI |
| Offline-first | Dites dengan mode pesawat di HP | SELESAI |
| REST API GET dan POST | `ApiService` | SELESAI |
| Firebase Authentication | `AuthService`, `AuthGate` | SELESAI |
| Cloud Firestore | `CloudService`, `SyncService` | SELESAI |
| Security Rules | Terpasang di server, lulus di emulator dan Rules Playground | SELESAI |
| Notifikasi FCM | `MessagingService`, dites pada tiga kondisi | SELESAI |
| Pengingat harian | `ReminderService`, muncul saat aplikasi mati | SELESAI |
| Username dan umur | `UserProfile`, tersimpan di Firebase asli | SELESAI |
| Tema terang dan gelap | `AppTheme`, `SettingsState.setThemeMode` | SELESAI |
| Unit, widget, dan integration test | 53, 47, dan 1 test lulus | SELESAI |
| APK dan AAB release | Bertanda tangan keystore sendiri, APK 1.0.1 dites di HP. Tag `v1.0.0` dan `v1.0.1` ada | SELESAI |
| Video demo | [3 menit 48 detik](https://drive.google.com/drive/folders/1wzD4Kwm-f2JuR10c9bt6ul1ilbfHUck4), direkam di HP dari APK release 1.0.1 | SELESAI |
| Laporan PDF | 18 halaman, tautan video sudah diisi | SELESAI |
| Temuan DevTools | Empat panel, lihat [TAHAP_6.md](TAHAP_6.md) | SELESAI |

## 5. Fitur yang masih dikerjakan

| Bagian | Sudah ada | Kurangnya | Status |
|---|---|---|---|
| Presentasi | 10 slide dengan catatan pembicara | Perlu dibaca dan disetujui kelompok | SEBAGIAN |

## 6. Fitur yang belum dibuat

| Bagian | Diwajibkan soal? | Status |
|---|---|---|
| Lupa kata sandi | Tidak | BELUM |
| Foto profil (sekarang huruf pertama nama) | Tidak | BELUM |
| Username yang dijamin unik | Tidak | BELUM |

## 7. Struktur folder

```
lib/
  main.dart         titik awal dan MultiProvider
  auth_gate.dart    memilih Login atau halaman utama
  models/           Habit, DailyCheck, Quote, AppUser, UserProfile, Reminder
  state/            AccountState, HabitState, SettingsState
  services/         REST API, Firebase, sinkronisasi, pengingat
  storage/          SQLite dan SharedPreferences
  pages/            halaman
  widgets/          potongan tampilan
  theme/            tema terang dan gelap
  utils/            perhitungan streak, validasi, teks tanggal
test/               unit, widget, dan helpers (layanan tiruan)
integration_test/   alur lengkap di HP
tool/               uji Security Rules dan pembuat keystore
```

Fungsi setiap file ada di [STRUKTUR_PROYEK.md](STRUKTUR_PROYEK.md).

## 8. Dependencies yang digunakan

| Paket | Versi | Kegunaan |
|---|---|---|
| `provider` | 6.1.6 | State management |
| `sqflite`, `path` | 2.4.8, 1.9.1 | SQLite |
| `shared_preferences` | 2.5.6 | Pengaturan sederhana |
| `http` | 1.7.0 | REST API |
| `firebase_core` | 5.3.0 | Menghubungkan ke Firebase |
| `firebase_auth` | 7.2.0 | Akun |
| `cloud_firestore` | 7.3.0 | Database server |
| `firebase_messaging` | 17.2.0 | Notifikasi FCM |
| `flutter_local_notifications` | 23.2.0 | Pengingat di HP |
| `timezone`, `flutter_timezone` | 0.11.2, 5.1.1 | Zona waktu pengingat |

Khusus pengembangan: `flutter_test`, `integration_test`, `flutter_lints`,
`sqflite_common_ffi`, `shared_preferences_platform_interface`,
`flutter_launcher_icons`, `flutter_native_splash`.

## 9. Implementasi Provider

`MultiProvider` dipasang di atas `MaterialApp` pada `lib/main.dart`.

| Class | Isi | Method utama |
|---|---|---|
| `AccountState` | Pengguna dan profilnya | `login`, `register`, `updateProfile`, `logout` |
| `HabitState` | Kebiasaan, centang, streak, pengingat | `add`, `update`, `delete`, `toggle`, `streakOf` |
| `SettingsState` | Tema, pengingat, email terakhir | `load`, `setThemeMode`, `setReminderOn` |

| Cara membaca | Contoh pemakaian |
|---|---|
| `context.watch` | `DashboardPage`, `StatisticsPage`, `HabitCard` |
| `context.select` | Tema di `StreakUpApp`, `ReminderTile` |
| `context.read` | Aksi tombol, misalnya di `HabitFormPage` |
| `Consumer` | Pilihan tema di `ProfilePage` |

`CloudService`, `ReminderService`, dan `QuoteRepository` memakai `Provider` biasa
karena tidak memberi tahu perubahan.

## 10. Implementasi penyimpanan lokal

**SQLite** (`DatabaseHelper`, file `habits.db`, versi 2)

| Tabel | Kunci | Kolom lain |
|---|---|---|
| `habits` | `id` | `name`, `category`, `target_per_week`, `reminder_minutes`, `user_id`, `deleted`, `synced` |
| `habit_checks` | `habit_id` + `date` | `done`, `synced` |

- Semua nilai dari pengguna dikirim lewat parameter `?`.
- `onUpgrade` memindahkan database versi 1 tanpa kehilangan data.
- Tanggal disimpan sebagai teks `YYYY-MM-DD`, jadi streak dihitung dari tanggal,
  bukan dari selisih jam.

**SharedPreferences** (`SettingsStorage`): tema, status pengingat, email
terakhir, dan kutipan terakhir. Kata sandi tidak pernah disimpan.

## 11. Implementasi REST API

| Metode | Endpoint | Method | Hasil di HP |
|---|---|---|---|
| GET | `https://dummyjson.com/quotes/random` | `ApiService.fetchQuote` | 200, 483 ms |
| POST | `https://jsonplaceholder.typicode.com/posts` | `ApiService.sendQuote` | 201, 968 ms |

- `Quote.fromJson` dan `Quote.toJson` mengubah data.
- Batas waktu 10 detik. Semua kegagalan menjadi `ApiException` dengan pesan
  bahasa Indonesia.
- `QuoteCard` memakai `FutureBuilder` untuk keadaan loading, error, kosong, dan
  berhasil.
- Saat offline, `QuoteRepository` memakai kutipan terakhir yang tersimpan.
- JSONPlaceholder adalah server latihan. Server menjawab berhasil, tetapi datanya
  tidak benar-benar disimpan.

## 12. Implementasi Firebase

**Authentication:** email dan kata sandi. `AuthGate` membaca
`AuthService.userChanges`, jadi sesi tetap aktif setelah aplikasi ditutup.

**Firestore**

| Lokasi | Isi |
|---|---|
| `users/{uid}` | `username`, `age`, `fcm_token` |
| `users/{uid}/habits/{habitId}` | `id`, `name`, `category`, `target_per_week`, `reminder_minutes` |
| `users/{uid}/checks/{habitId_tanggal}` | `habit_id`, `date`, `done` |

`CloudStatusCard` memakai `StreamBuilder` untuk membaca data server secara
realtime.

**Security Rules** (`firestore.rules`): hanya pemilik `uid` yang bisa membaca dan
menulis, isi data diperiksa, dan koleksi lain ditolak. Versi terbaru dipasang ke
server pada 25 Desember 2026. Akses tanpa login ke server asli dijawab 403.

**FCM** (`MessagingService`), dites dengan Firebase asli:

| Kondisi aplikasi | Hasil |
|---|---|
| Dibuka | Muncul SnackBar ([foto](bukti/fcm_aplikasi_dibuka.png)) |
| Di belakang layar | Muncul di panel notifikasi ([foto](bukti/fcm_panel.png)) |
| Ditutup | Muncul di panel notifikasi ([foto](bukti/fcm_panel.png)) |

Pesannya dikirim lewat Firebase CLI, bukan Console. Ketiga keadaan dites ulang pada
APK akhir dan berhasil.

Pengingat sesuai jam kebiasaan dijadwalkan di HP, bukan lewat FCM. FCM terjadwal
per pengguna membutuhkan Cloud Functions, yang hanya ada di paket berbayar.

## 13. Implementasi offline-first

```
Pengguna mengubah data
  -> SQLite (synced = 0) -> tampilan langsung berubah
  -> SyncService.push() mengirim ke Firestore
       berhasil: synced = 1
       gagal   : tetap 0, dikirim lagi saat server memberi kabar,
                 saat ada perubahan baru, atau saat aplikasi dibuka lagi

Data di server berubah
  -> SyncService menggabungkannya ke SQLite
     (perubahan lokal yang belum terkirim tidak ditimpa)
```

`SyncStatus` punya empat nilai: `syncing`, `synced`, `offline`, dan `failed`.
Status `synced` baru muncul setelah semua data diterima dan terkirim.

Dites di HP dengan mode pesawat, memakai Firebase asli:

| Langkah | Hasil |
|---|---|
| Aplikasi dibuka dari keadaan mati | Tetap masuk, data dan kutipan tampil |
| Tambah kebiasaan, tutup, buka lagi | Data tetap ada |
| Centang kebiasaan | Profil menampilkan "2 perubahan menunggu dikirim" |
| Pengingat pukul 02:31, aplikasi mati | Muncul pukul 02:31:00 |
| Mode pesawat dimatikan | Terkirim sendiri dalam 6 detik |

Bila dua HP mengubah data yang sama, yang terakhir terkirim yang dipakai.

## 14. Hasil pengujian

Dijalankan pada 25 Desember 2026, setelah perbaikan audit.

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | No issues found |
| Unit test | 53 lulus |
| Widget test | 47 lulus |
| Integration test di HP | 1 lulus, dengan akun dan server tiruan |
| Cakupan kode unit dan widget test | 87,9% (1350 dari 1535 baris) |
| Uji Security Rules di emulator | 25 dari 25 lulus |
| Rules Playground | Pemilik diizinkan, akun lain dan tanpa login ditolak ([foto](bukti/rules_playground.png)) |
| `flutter build apk --debug` | Berhasil, 179,7 MB |
| `flutter build apk --release` | Berhasil, 56,3 MB |
| `flutter build appbundle --release` | Berhasil, 56,0 MB |
| Tanda tangan APK dan AAB | `CN=Syafaruddin, OU=KebiasaanKu, C=ID`, sidik jari keduanya sama |

- Perangkat: Android 16, layar 1220x2712, 120 Hz.
- `cloud_service.dart`, `messaging_service.dart`, dan `reminder_service.dart`
  cakupannya 0% karena test memakai penggantinya. Ketiganya diuji langsung di HP.
- `test/widget/responsive_test.dart` membuka semua halaman pada lima ukuran layar
  (320 sampai 800 dp), huruf sampai 200%, kedua tema. Kontras teks ikut diperiksa.

APK 1.0.0 dites di HP dengan Firebase asli, setelah aplikasi lama dihapus:

| Yang dites | Hasil |
|---|---|
| Pasang baru dan masuk dengan akun lama | Kebiasaan, centang, username, dan umur kembali dari server |
| Tambah, centang, dan hapus kebiasaan | Lulus, statistik dan server ikut berubah |
| Pengingat pukul 03:14, aplikasi ditutup | Muncul pukul 03:14:01 |
| Sesi masuk setelah aplikasi ditutup | Tetap aktif |
| FCM saat dibuka, di belakang layar, dan ditutup | Ketiganya diterima |
| Crash dan penolakan server di log | Tidak ada |

Versi 1.0.1 hanya mengganti nama aplikasi menjadi StreakUp. Setelah dipasang sebagai
pembaruan, hasilnya:

| Yang dites | Hasil |
|---|---|
| Sesi masuk dan data setelah pembaruan | Tetap ada, 4 kebiasaan dan 10 centang |
| Tambah, centang, hapus, dan sinkronisasi | Lulus |
| FCM saat dibuka, di belakang layar, dan ditutup | Ketiganya diterima |
| Crash dan penolakan server di log | Tidak ada |

Analyze, unit test, dan widget test diulang pada 1.0.1. Integration test, pengingat,
REST API, dan mode pesawat dites sebelum nama diganti dan belum diulang.

**Belum diuji:** AAB di Google Play, HP selain satu perangkat ini, dan HP yang di-restart.

## 15. Bug yang ditemukan

Nomor 1 sampai 6 ditemukan saat audit, sisanya pada tahap sebelumnya.

| No | Bug | Cara dibuktikan |
|---|---|---|
| 1 | Kebiasaan yang sudah dicentang tetap diingatkan hari itu | Jadwal alarm Android di HP |
| 2 | Aplikasi yang terus dibuka melewati tengah malam masih menampilkan centang kemarin | Test gagal sebelum diperbaiki |
| 3 | Sinkronisasi yang gagal tidak dicoba lagi saat aplikasi dibuka kembali | Test gagal sebelum diperbaiki |
| 4 | Gagal mencentang atau menghapus tidak memunculkan pesan | Test gagal sebelum diperbaiki |
| 5 | File `.jks` di luar folder `android/` tidak diabaikan Git | `git check-ignore` |
| 6 | Test sinkronisasi kadang gagal saat laptop sibuk | Gagal saat dua proses test berjalan |
| 7 | Centang kemarin tampil saat aplikasi dibuka lagi keesokan harinya | Test gagal sebelum diperbaiki |
| 8 | Statistik di Profil meluber pada layar 320 dp, huruf 200% | Test layar kecil |

Penyebab nomor 1: plugin notifikasi mengabaikan tanggal pada jadwal berulang dan
hanya memakai jamnya. Kode lama meminta "mulai besok", tetapi alarmnya tetap
terpasang untuk hari ini.

## 16. Bug yang sudah diperbaiki

| No | Perbaikan | File |
|---|---|---|
| 1 | `reminderTimes()` menyusun jadwal yang melewati hari ini. Di HP, alarm berpindah dari 25 ke 26 Desember | `habit_stats.dart`, `reminder.dart`, `reminder_service.dart` |
| 2 | `Timer` sampai tengah malam memperbarui tampilan | `main_page.dart`, `habit_state.dart` |
| 3 | `HabitState.refreshToday()` memanggil `retrySync()` bila statusnya gagal | `habit_state.dart` |
| 4 | `saveOrWarn()` menampilkan "Gagal menyimpan. Coba lagi." | `save_or_warn.dart` dan pemakainya |
| 5 | `*.jks`, `*.keystore`, dan `key.properties` diabaikan di semua folder | `.gitignore` |
| 6 | Test menunggu sampai datanya siap, bukan 150 ms tetap | `sync_service_test.dart` |
| 7 | `AppLifecycleListener` memperbarui tampilan | `main_page.dart` |
| 8 | Memakai `Wrap` | `profile_stats.dart` |

## 17. Bug yang belum diperbaiki

| Masalah | Penjelasan | Status |
|---|---|---|
| Pengingat setelah HP di-restart | Restart belum dites. Saat aplikasi diperbarui, HP uji (Xiaomi) menolak menjalankannya di belakang layar, jadi hal yang sama mungkin terjadi setelah restart. Pengingat terpasang lagi saat aplikasi dibuka | PERLU VERIFIKASI |
| Tiga baris error Flutter di log | Muncul sekali saat tes di HP dan isinya tidak sempat terbaca. Tidak terulang pada dua percobaan berikutnya, dan tidak ada crash | PERLU VERIFIKASI |

Keterbatasan yang disengaja:

- Bila kebiasaan dicentang sebelum jam pengingatnya lalu aplikasi tidak dibuka
  lebih dari 7 hari, pengingat untuk hari yang sama berhenti setelah satu kali.
- Satu akun hanya menyimpan satu token FCM, yaitu HP yang terakhir dipakai.

## 18. Daftar file yang diubah

Selama audit:

| File | Perubahan |
|---|---|
| `lib/models/reminder.dart` | Satu pengingat bisa punya beberapa jadwal |
| `lib/utils/habit_stats.dart` | `reminderTimes` menggantikan `nextReminder` |
| `lib/services/reminder_service.dart` | Memasang jadwal harian, mingguan, atau sekali |
| `lib/state/habit_state.dart` | `untilTomorrow`, `refreshToday` mencoba sinkron lagi |
| `lib/pages/main_page.dart` | Pembaruan saat tengah malam |
| `lib/widgets/save_or_warn.dart` | Baru: pesan bila gagal menyimpan |
| `lib/widgets/habit_card.dart`, `lib/widgets/week_checks.dart` | Memakai `saveOrWarn` |
| `lib/pages/habit_form_page.dart`, `lib/pages/habit_detail_page.dart` | Memakai `saveOrWarn` |
| `.gitignore` | Mengabaikan file kunci di semua folder |
| `test/widget/responsive_test.dart` | Baru: semua halaman di berbagai layar |
| `test/widget/new_day_test.dart`, `test/widget/habit_pages_test.dart` | Test bug nomor 2 dan 4 |
| `test/unit/sync_service_test.dart`, `test/unit/habit_stats_test.dart` | Test bug nomor 1, 3, dan 6 |

Perubahan sebelum audit ada di [CATATAN_PERUBAHAN.md](CATATAN_PERUBAHAN.md).

## 19. Kendala pengembangan

- Authentication belum aktif di Firebase Console, sehingga pendaftaran pertama
  gagal. Selesai setelah Email/Password diaktifkan.
- Cloud Functions berbayar, jadi pengingat per jam dibuat di HP.
- Build release gagal bila dijalankan bersamaan dengan `flutter test`. Keduanya
  harus dijalankan bergantian.
- Integration test gagal menekan tombol karena keyboard HP. Test sekarang menutup
  keyboard lebih dulu.
- Proyek dibangun ulang dari versi pertama, sehingga draf laporan harus ditulis
  ulang.

## 20. Rekomendasi pekerjaan berikutnya

Urut dari yang paling penting. Batas pengumpulan: 26 Desember 2026.

1. Zahrah melakukan commit dari akunnya sendiri.
2. Kelompok membaca laporan dan presentasi sebelum dikumpulkan.
3. Restart HP untuk memastikan pengingat, dengan "Mulai otomatis" dinyalakan.

Kode dan dokumentasi disusun dengan bantuan AI (Claude).
