# Tahap 5: Firebase

## 1. Penjelasan fitur

| Fitur | Cara kerja |
|---|---|
| Daftar dan masuk | Firebase Authentication dengan email dan kata sandi |
| Sesi tetap aktif | `AuthGate` langsung membuka Beranda bila sesi masih ada |
| Data per akun | Setiap data disimpan di bawah `users/{uid}` |
| Sinkronisasi | SQLite dan Firestore disamakan otomatis, termasuk setelah offline |
| Realtime | Perubahan di server langsung tampil di HP |
| Notifikasi FCM | Izin, token per akun, dan pesan dari Firebase Console |
| Pengingat harian | Notifikasi sesuai jam setiap kebiasaan |

Project Firebase: `kebiasaanku-3d837`.

## 2. Alur login

```
AuthService (Firebase) -> AccountState -> AuthGate -> LoginPage atau MainPage
                                |
                                +-> HabitState.openUser(uid)  data dan sinkronisasi
                                +-> MessagingService.start()  izin dan token
```

Halaman login tidak memanggil Navigator. Begitu status masuk berubah,
`AuthGate` mengganti halamannya sendiri.

Data yang dibuat sebelum ada login otomatis menjadi milik akun pertama yang
masuk di HP itu.

## 3. Alur sinkronisasi

```
Kirim : tombol -> SQLite (synced = 0) -> tampilan berubah
                       -> Firestore -> synced = 1
Terima: Firestore berubah -> digabung ke SQLite -> tampilan berubah
```

- **Offline:** data tetap di SQLite dengan `synced = 0`. Begitu server memberi
  kabar lagi, semua yang tertunda dikirim.
- **Tidak saling menimpa:** data server tidak menimpa perubahan di HP yang belum
  terkirim. Bila dua HP mengubah kebiasaan yang sama, yang terakhir terkirim
  yang dipakai.
- **Hapus:** baris diberi `deleted = 1` dulu, lalu dibuang setelah server juga
  menghapusnya.

Kartu di halaman Profil memakai `StreamBuilder` untuk menampilkan jumlah data di
server secara realtime.

## 4. Security Rules

Aturannya ada di `firestore.rules`:
- Hanya pemilik `uid` yang bisa membaca dan menulis datanya.
- Isi data ikut diperiksa, misalnya target harus 1 sampai 7.
- Koleksi lain ditolak.

Menguji aturan di laptop (membutuhkan Java 21 atau lebih baru):

```
firebase emulators:exec --only firestore "node tool/test_rules.js"
```

Memasang aturan ke project asli:

```
firebase deploy --only firestore:rules
```

**Rules Playground** (wajib menurut soal): buka Firestore Database > Rules >
Rules Playground. Pilih `get`, isi lokasi `users/UID_KAMU/habits/x`, lalu coba
dengan uid sendiri (diizinkan), uid lain (ditolak), dan tanpa login (ditolak).
Simpan tangkapan layarnya untuk laporan.

## 5. Notifikasi

Ada dua jenis:

| Jenis | Pengirim | Kegunaan |
|---|---|---|
| FCM | Firebase Console | Pesan dari server, misalnya pengingat umum |
| Pengingat | Android di HP | Sesuai jam setiap kebiasaan, tetap jalan saat offline |

Pengingat per jam tidak dikirim lewat FCM karena membutuhkan Cloud Functions,
yang hanya ada di paket berbayar (Blaze). Untuk pengingat umum lewat FCM,
Firebase Console bisa menjadwalkan pesan berulang setiap hari.

Menguji FCM:
1. Jalankan `flutter run`, masuk, lalu salin tulisan setelah `Token FCM:` di
   terminal.
2. Buka Firebase Console > Messaging, buat pesan, pilih **Send test message**,
   dan tempelkan token.
3. Kirim tiga kali: saat aplikasi dibuka (muncul SnackBar), saat di belakang
   layar, dan saat ditutup dari daftar aplikasi terbaru (muncul di panel
   notifikasi).

Hasil tes 24 Desember 2026 di HP Android 16, dengan project Firebase asli.
Pesan dikirim lewat Firebase CLI (`messaging_send_message`), bukan dari Console:

| Kondisi | Hasil |
|---|---|
| Aplikasi dibuka | Muncul SnackBar ([foto](bukti/fcm_aplikasi_dibuka.png)) |
| Di belakang layar | Muncul di panel notifikasi |
| Ditutup dari daftar aplikasi terbaru | Muncul di panel notifikasi |

Token bersifat pribadi, jadi jangan ditulis di laporan atau GitHub.

## 6. Dependencies

| Paket | Kegunaan |
|---|---|
| `firebase_core` | Menghubungkan aplikasi ke Firebase |
| `firebase_auth` | Daftar, masuk, dan keluar |
| `cloud_firestore` | Database di server |
| `firebase_messaging` | Notifikasi FCM |
| `flutter_local_notifications` | Pengingat harian di HP |
| `timezone`, `flutter_timezone` | Menghitung jam sesuai zona waktu HP |

## 7. File yang dibuat atau diubah

| File | Fungsi |
|---|---|
| `lib/firebase_options.dart` | Konfigurasi hasil FlutterFire CLI |
| `lib/auth_gate.dart` | Memilih halaman masuk atau halaman utama |
| `lib/models/app_user.dart` | Data pengguna yang sedang masuk |
| `lib/models/reminder.dart` | Satu jadwal pengingat |
| `lib/services/auth_service.dart` | Firebase Authentication dan pesan errornya |
| `lib/services/cloud_service.dart` | Membaca dan menulis Firestore |
| `lib/services/sync_service.dart` | Menyamakan SQLite dengan Firestore |
| `lib/services/messaging_service.dart` | Izin, token, dan pesan FCM |
| `lib/services/reminder_service.dart` | Menjadwalkan pengingat di HP |
| `lib/state/account_state.dart` | Status masuk pengguna |
| `lib/state/habit_state.dart` | Data per akun dan jumlah yang belum terkirim |
| `lib/state/settings_state.dart` | Ditambah pilihan pengingat |
| `lib/storage/database_helper.dart` | Database versi 2 dan fungsi sinkronisasi |
| `lib/widgets/cloud_status_card.dart` | Status server dengan `StreamBuilder` |
| `lib/pages/login_page.dart`, `register_page.dart` | Memakai akun asli |
| `lib/pages/profile_page.dart` | Data akun, status server, dan pengingat |
| `firestore.rules`, `firebase.json`, `.firebaserc` | Aturan dan pengaturan project |
| `android/app/google-services.json` | Konfigurasi Android dari Firebase |
| `tool/test_rules.js` | Menguji Security Rules |
| `test/helpers/fake_services.dart` | Firebase tiruan untuk test |
| `test/unit/sync_service_test.dart` | Menguji sinkronisasi dan offline |

## 8. Menjalankan

1. Di Firebase Console, buka Security > Authentication, klik **Get started**
   bila belum pernah, lalu aktifkan Email/Password di tab Sign-in method.
2. Pasang aturan: `firebase deploy --only firestore:rules`.
3. Hentikan aplikasi lama, lalu jalankan `flutter run`.

Untuk mencoba tanpa menyentuh data asli, jalankan
`firebase emulators:start --only auth,firestore`, lalu
`adb reverse tcp:9099 tcp:9099`, `adb reverse tcp:8080 tcp:8080`, dan
`flutter run --dart-define=USE_EMULATOR=true`.

## 9. Checklist

- [x] Security Rules sudah dipasang ke project asli
- [ ] Daftar akun, keluar, dan masuk lagi berhasil
- [ ] Sandi salah menampilkan pesan
- [ ] Aplikasi dibuka ulang tanpa harus masuk lagi
- [x] Profil menampilkan jumlah kebiasaan di server
- [ ] Mode pesawat: perubahan menunggu, lalu terkirim saat online
- [ ] Pengingat muncul sesuai jam
- [ ] Rules Playground sudah dicoba dan difoto
- [x] FCM diterima saat aplikasi dibuka, di belakang layar, dan ditutup
- [x] `flutter analyze` dan `flutter test` lulus
