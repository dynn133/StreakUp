# KebiasaanKu

Habit tracker Android untuk mahasiswa: centang harian, hitungan beruntun
(streak), statistik mingguan, dan pengingat. Proyek akhir Pemrograman Mobile,
Soal F.

## Anggota kelompok

| Nama | NIM | Pembagian tugas |
|---|---|---|
| (isi) | (isi) | (isi) |

## Status fitur

- [x] Navigasi, kerangka 8 halaman, dan Provider
- [x] Tambah, edit, hapus, dan centang kebiasaan
- [x] Streak dan statistik mingguan
- [x] Kutipan motivasi (GET) dan pengiriman kebiasaan baru (POST simulasi)
- [x] shared_preferences dan SQLite, data tetap tampil saat offline
- [x] Antrean kirim ulang ke API untuk kebiasaan yang dibuat saat offline
- [x] Login Firebase Authentication dengan sesi yang tetap aktif
- [x] Sinkronisasi dua arah SQLite dan Firestore, termasuk perubahan offline
- [x] Security Rules berdasarkan uid
- [x] FCM: izin, penyimpanan token, dan pesan saat aplikasi dibuka
- [ ] Uji notifikasi pada foreground, background, dan terminated
- [ ] Pengingat harian sesuai jam kebiasaan
- [x] Integration test
- [ ] Ikon, splash screen, signing, APK dan AAB release

Project Firebase: `kebiasaanku-3d837`. Metode login Email/Password harus aktif di
Firebase Console.

## Menjalankan

```
flutter pub get
flutter run
```

## Pengujian

```
flutter analyze
flutter test
```

Integration test dan uji Security Rules memakai Firebase Emulator, bukan data
asli. Perlu Java 25 (tersedia di folder `jbr` milik Android Studio) dan emulator
Android:

```
firebase emulators:start --only auth,firestore
node tool/test_rules.js
flutter test integration_test/app_test.dart -d emulator-5554 --dart-define=USE_EMULATOR=true
```

## Endpoint API

| Metode | URL | Kegunaan |
|---|---|---|
| GET | https://dummyjson.com/quotes/random | Kutipan di Beranda |
| POST | https://jsonplaceholder.typicode.com/posts | Simulasi kirim kebiasaan baru; server tidak menyimpannya |

## Struktur data SQLite

- `habits`: id (PK), user, name, target_per_week, reminder_minutes, sent, dirty, deleted
- `habit_logs`: habit_id dan date (PK gabungan), done, dirty

Penanda: `sent` sudah terkirim ke API simulasi, `dirty` belum diterima Firestore,
`deleted` dihapus dan menunggu diterima Firestore.

## Struktur data Firestore

- `users/{uid}`: fcmTokens (daftar token perangkat)
- `users/{uid}/habits/{id}`: id, name, targetPerWeek, reminderMinutes
- `users/{uid}/logs/{id_tanggal}`: habitId, date (yyyy-MM-dd), done

Aturan akses ada di `firestore.rules`. Bila data yang sama diubah di dua perangkat,
perubahan yang terakhir sampai ke server yang dipakai.

## Struktur

```
lib/
  main.dart, auth_gate.dart
  models/     Habit, HabitLog, Quote, AppUser
  state/      AuthState, HabitState, SettingsState (ChangeNotifier)
  services/   Auth, API, kutipan, Firestore, sinkronisasi, dan FCM
  storage/    PreferencesStorage, HabitDatabase
  pages/      halaman aplikasi
  utils/      pembantu tanggal
test/         helpers, unit, widget
tool/         penguji Security Rules
```

## Penggunaan alat bantu AI

Kerangka, API, penyimpanan lokal, Firebase, dan test dibuat dengan bantuan Claude (Anthropic).
