# Catatan Perubahan

Urut dari yang terbaru.

## 25 Desember 2026: Nama StreakUp, versi 1.0.1

- Nama yang terlihat pengguna diganti dari KebiasaanKu (nama pada soal) menjadi
  StreakUp: di bawah ikon, halaman Login, Profil, dan pesan FCM.
- `KebiasaanKuApp` menjadi `StreakUpApp`.
- Application ID, nama paket Dart, dan project Firebase tetap. Karena itu versi ini
  terpasang sebagai pembaruan dan data pengguna tidak hilang.

## 25 Desember 2026: Audit

**Diperbaiki**

- Kebiasaan yang sudah dicentang tidak lagi diingatkan pada hari yang sama.
  Plugin notifikasi mengabaikan tanggal pada jadwal berulang, jadi hari ini
  dilewati dengan enam jadwal mingguan dan satu jadwal sekali.
- Tampilan berganti hari pada tengah malam walaupun aplikasi terus dibuka.
- Sinkronisasi yang gagal dicoba lagi saat aplikasi dibuka kembali.
- Gagal mencentang atau menghapus sekarang memunculkan pesan.
- Test sinkronisasi tidak lagi bergantung pada kecepatan laptop.

**Ditambah**

- `lib/widgets/save_or_warn.dart`, dipakai empat halaman dan widget.
- `test/widget/responsive_test.dart` untuk semua halaman pada lima ukuran layar.
- `*.jks`, `*.keystore`, dan `key.properties` di `.gitignore` utama.

**Diganti**

- `nextReminder` menjadi `reminderTimes`, dan `Reminder.time` menjadi
  `Reminder.times`.

Database, Security Rules, dan dependency tidak berubah selama audit.

## 25 Desember 2026: Username dan umur

- Isian username dan umur di Daftar dan Profil.
- `firestore.rules` mengizinkan dan memeriksa keduanya. Sudah dipasang ke server.
- Token FCM disimpan dengan `merge`, supaya username dan umur tidak terhapus.

## 25 Desember 2026: Halaman Profil

- Avatar, statistik, empat status sinkronisasi, izin notifikasi, dan Tentang
  aplikasi. Rincian: [PROFIL.md](PROFIL.md).

## 25 Desember 2026: Tahap 7, rilis

- Ikon, splash, versi 1.0.0, pengaturan tanda tangan, dan pengecilan ukuran.
- APK dan AAB ditandatangani dengan keystore sendiri.
  Rincian: [TAHAP_7.md](TAHAP_7.md).

## 25 Desember 2026: Tahap 6, testing

- Integration test dan temuan DevTools.
- Centang kemarin tidak lagi tampil saat aplikasi dibuka keesokan harinya.
  Rincian: [TAHAP_6.md](TAHAP_6.md).

## 24 Desember 2026: Tahap 1 sampai 5

- Proyek dibangun ulang: model, state, halaman, SQLite, REST API, Authentication,
  Firestore, Security Rules, FCM, dan pengingat.
- Rincian: [1](TAHAP_1.md), [2](TAHAP_2.md), [3](TAHAP_3.md), [4](TAHAP_4.md),
  [5](TAHAP_5.md).

## 23 Desember 2026: Versi pertama

- Versi awal aplikasi, sekarang hanya disimpan sebagai acuan.
