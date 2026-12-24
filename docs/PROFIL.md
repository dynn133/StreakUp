# Peningkatan halaman Profil

![Profil mode gelap dan terang](bukti/profil_gelap_terang.png)

## 1. Yang bertambah

| Bagian | Penjelasan |
|---|---|
| Profil pengguna | Avatar berisi huruf pertama nama, nama, username, umur, email, dan tombol ubah profil |
| Statistik | Kebiasaan aktif, total selesai, dan streak terbaik |
| Sinkronisasi | Empat status: tersinkron, menyinkronkan, offline, dan gagal |
| Pengingat | Mengikuti izin notifikasi Android dan menyebut jumlah pengingat |
| Tentang aplikasi | Nama, versi, dan penjelasan singkat |

Pilihan tema, tombol Keluar beserta dialognya, dan menu bawah tidak berubah.

Avatar memakai huruf, bukan foto. Foto memerlukan Firebase Storage dan
dependency baru untuk memilih gambar.

### Username dan umur

Diisi saat Daftar dan bisa diubah lewat ikon pensil di Profil. Akun lama tetap
bisa dipakai dan mengisinya nanti dari Profil.

| Isian | Aturan |
|---|---|
| Username | 3 sampai 20 huruf, angka, titik, atau garis bawah. Disimpan dengan huruf kecil |
| Umur | 5 sampai 120 tahun |

Keduanya disimpan di dokumen `users/{uid}` pada Firestore. Aturannya diperiksa
di aplikasi (`validators.dart`) dan di server (`firestore.rules`). Username
belum dijamin unik, dan masuk ke aplikasi tetap memakai email.

## 2. Sumber data statistik

Semua angka dihitung `HabitState` dari data SQLite.

| Angka | Cara menghitung |
|---|---|
| Kebiasaan aktif | Jumlah kebiasaan yang belum dihapus |
| Total selesai | Jumlah semua centang dari kebiasaan tersebut |
| Streak terbaik | Rangkaian hari terpanjang yang pernah dicapai satu kebiasaan |

Centang milik kebiasaan yang sudah dihapus tidak ikut dihitung.

## 3. Status sinkronisasi

`SyncService` menentukan statusnya, lalu `CloudStatusCard` menampilkannya.

| Status | Kapan tampil |
|---|---|
| Tersimpan di server | Semua data sudah diterima dan tidak ada yang menunggu dikirim |
| Menyinkronkan | Sedang menghubungkan atau mengirim |
| Sedang offline | Firestore kehilangan koneksi atau tidak menjawab 10 detik |
| Sinkronisasi gagal | Server menolak, misalnya karena Security Rules |

Saat offline atau gagal, ada tombol Coba lagi. Data tetap aman di HP.

![Status offline](bukti/profil_offline.png)

## 4. Pengingat

Saklar hanya menyala bila pengaturannya aktif **dan** Android mengizinkan
notifikasi. Bila izinnya belum ada, menekan saklar akan memintanya.

![Izin belum diberikan](bukti/profil_izin.png)

## 5. File

**File baru**

| File | Fungsi |
|---|---|
| `lib/models/user_profile.dart` | Data username dan umur |
| `lib/widgets/profile_header.dart` | Avatar, data pengguna, dan tombol ubah profil |
| `lib/widgets/profile_fields.dart` | Isian nama, username, dan umur untuk Daftar dan Profil |
| `lib/widgets/edit_profile_dialog.dart` | Dialog untuk mengubah profil |
| `lib/widgets/profile_stats.dart` | Kartu tiga angka statistik |
| `lib/widgets/reminder_tile.dart` | Saklar pengingat dan izinnya |
| `lib/widgets/about_card.dart` | Informasi aplikasi |
| `lib/utils/app_info.dart` | Nama, versi, dan penjelasan aplikasi |
| `test/widget/profile_features_test.dart` | Test fitur baru di Profil |
| `test/unit/user_profile_test.dart` | Test membaca profil dari Firestore |
| `test/unit/app_info_test.dart` | Memastikan versi sama dengan `pubspec.yaml` |
| `test/helpers/profile.dart` | Membuka dan menggulir Profil dalam test |

**File yang diubah**

| File | Perubahan |
|---|---|
| `lib/pages/profile_page.dart` | Menyusun widget baru |
| `lib/widgets/cloud_status_card.dart` | Menampilkan empat status |
| `lib/services/sync_service.dart` | Mencatat status sinkronisasi |
| `lib/pages/register_page.dart` | Isian username dan umur |
| `lib/utils/validators.dart` | Aturan username dan umur |
| `firestore.rules` | Mengizinkan dan memeriksa username dan umur |
| `lib/services/cloud_service.dart` | Memantau koneksi, membaca dan menyimpan profil |
| `lib/services/auth_service.dart` | `updateName`: mengubah nama di Firebase |
| `lib/services/reminder_service.dart` | Memeriksa dan meminta izin notifikasi |
| `lib/state/habit_state.dart` | `totalDone`, `bestStreak`, dan `retrySync` |
| `lib/state/account_state.dart` | Menyimpan dan mengubah profil pengguna |
| `lib/utils/habit_stats.dart` | `longestStreak` |
| `lib/main.dart` | Mendaftarkan `ReminderService` ke Provider |

Beberapa file di folder `test/` ikut disesuaikan. Tidak ada dependency baru.

## 6. Hasil pengujian

Dijalankan pada 25 Desember 2026, sebelum audit. Hasil terbaru ada di
[LAPORAN_PROGRES.md](LAPORAN_PROGRES.md).

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | No issues found |
| `flutter test` | 90 test lulus (50 unit, 40 widget), 24 di antaranya baru |
| Integration test di HP | 1 test lulus, termasuk mengisi username dan umur |
| Uji `firestore.rules` di emulator | 25 dari 25 lulus |

Test menemukan statistik meluber 20 piksel pada layar 320 dp dengan huruf 200%.
Sudah diperbaiki dengan `Wrap`.

Dites di HP Android 16 dengan versi release dan Firebase asli:

| Yang dites | Hasil |
|---|---|
| Statistik sama dengan data asli | Lulus |
| Terang berlaku di keempat tab, lalu Gelap dan Sistem | Lulus |
| Saklar pengingat menghapus lalu memasang kembali 2 alarm Android | Lulus |
| Izin notifikasi ditolak, lalu diberikan lagi | Lulus |
| Ubah nama dan tetap ada setelah dibuka ulang | Lulus |
| Mode pesawat menampilkan offline, lalu tersinkron lagi | Lulus |
| Batal pada dialog keluar | Lulus |

Status "Sinkronisasi gagal" hanya diuji lewat test otomatis, karena di HP
memerlukan server yang menolak data.

`firestore.rules` yang baru sudah dipasang ke Firebase pada 25 Desember 2026.
Username dan umur tersimpan di Firebase asli dan tetap ada setelah aplikasi dibuka
ulang.

## 7. Cara mencoba di HP

1. Sambungkan HP dengan USB debugging, lalu jalankan `flutter run`.
2. Masuk, lalu buka tab Profil.
3. Centang satu kebiasaan di Beranda. Total selesai di Profil harus bertambah 1.
4. Tekan ikon pensil, isi username dan umur, lalu Simpan.
5. Nyalakan mode pesawat. Kartu berubah menjadi "Sedang offline".
6. Matikan mode pesawat. Kartu kembali menampilkan data di server.
7. Pilih Terang, lalu buka tab lain untuk melihat temanya.
8. Tekan Keluar, lalu Batal. Halaman Profil harus tetap terbuka.
