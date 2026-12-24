# Panduan Pengujian

Semua perintah dijalankan dari folder proyek `kebiasaanku_v2`.

## 1. Tes otomatis di laptop

```
flutter pub get
flutter analyze
flutter test
```

Hasil yang benar: `No issues found` dan `All tests passed` dengan 100 test.
Tulisan "Belum terkirim: ..." di tengah hasil itu wajar, karena test sengaja
mencoba keadaan offline.

Cakupan kode: `flutter test --coverage`, hasilnya di `coverage/lcov.info`.

## 2. Integration test di HP

```
flutter devices
flutter test integration_test/app_test.dart -d ID_HP --no-uninstall
```

- `ID_HP` diambil dari perintah pertama.
- Jangan lupa `--no-uninstall`. Tanpa itu, aplikasi dan sesi masuknya terhapus.
- Jangan sentuh HP selama test.
- Setelah selesai, jalankan `flutter run` agar HP memakai aplikasi biasa.

## 3. Security Rules

Membutuhkan Node.js, Firebase CLI, dan Java 21 atau lebih baru.

```
firebase emulators:exec --only firestore "node tool/test_rules.js"
```

Hasil yang benar: `25 dari 25 lulus`.

**Rules Playground** ([hasil 25 Desember 2026](bukti/rules_playground.png)): buka Firebase Console > Firestore >
Rules > Rules Playground, pilih `get`, isi lokasi `users/UID_KAMU/habits/x`.

| Percobaan | Hasil yang benar |
|---|---|
| Masuk dengan uid sendiri | Diizinkan |
| Masuk dengan uid lain | Ditolak |
| Tanpa masuk | Ditolak |

## 4. Build

```
flutter build apk --debug
flutter build apk --release
flutter build appbundle --release
```

Dua perintah release membutuhkan keystore. Caranya ada di
[TAHAP_7.md](TAHAP_7.md). Jangan menjalankan `flutter test` bersamaan dengan build
release.

## 5. Tes manual di HP

Kolom terakhir adalah hasil terakhir yang benar-benar dicoba.

**Akun dan profil**

| Langkah | Hasil yang benar | Terakhir dites |
|---|---|---|
| Daftar dengan data lengkap | Masuk ke Beranda | Lulus, tanpa isian username di Firebase asli |
| Masuk dengan sandi salah | "Email atau kata sandi salah." | Lulus, emulator Firebase |
| Tutup lalu buka aplikasi | Tetap masuk | Lulus |
| Isi username dan umur di Profil | Tampil dan tetap ada | Lulus |

**Kebiasaan**

| Langkah | Hasil yang benar | Terakhir dites |
|---|---|---|
| Tambah, centang, lalu hapus kebiasaan | Beranda, Statistik, dan Profil ikut berubah | Lulus |
| Pilih tema Terang | Semua tab menjadi terang | Lulus |

**Offline**

| Langkah | Hasil yang benar | Terakhir dites |
|---|---|---|
| Nyalakan mode pesawat, buka aplikasi | Data tetap tampil | Lulus |
| Tambah dan centang kebiasaan | Profil: "perubahan menunggu dikirim" | Lulus |
| Matikan mode pesawat | Terkirim sendiri | Lulus, 6 detik |

**Pengingat**

| Langkah | Hasil yang benar | Terakhir dites |
|---|---|---|
| Atur jam 2 menit lagi, tutup aplikasi | Notifikasi muncul tepat waktu | Lulus |
| Centang sebelum jamnya | Hari ini tidak diingatkan | Lulus, lewat jadwal alarm |
| Matikan saklar pengingat | Tidak ada pengingat | Lulus, lewat jadwal alarm |
| Restart HP | Pengingat tetap muncul | Belum dites |

Di HP Xiaomi, nyalakan "Mulai otomatis" untuk StreakUp di pengaturan HP.

**FCM**

1. Jalankan `flutter run`, lalu salin tulisan setelah `Token FCM:` di terminal.
2. Kirim pesan uji dari Firebase Console > Messaging > Send test message.

| Kondisi | Hasil yang benar | Terakhir dites |
|---|---|---|
| Aplikasi dibuka | SnackBar | Lulus |
| Di belakang layar | Panel notifikasi | Lulus |
| Ditutup | Panel notifikasi | Lulus |

Token bersifat pribadi. Jangan ditulis di laporan atau dikirim ke orang lain.

## 6. Mencoba tanpa menyentuh data asli

```
firebase emulators:start --only auth,firestore
adb reverse tcp:9099 tcp:9099
adb reverse tcp:8080 tcp:8080
flutter run --dart-define=USE_EMULATOR=true
```
