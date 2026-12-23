# Tahap 3: Penyimpanan lokal

## 1. Penjelasan

Data tidak lagi hilang saat aplikasi ditutup. Ada dua tempat penyimpanan:

| Tempat | Isi | Alasan |
|---|---|---|
| SQLite | Kebiasaan dan centang harian | Datanya banyak dan saling berhubungan |
| SharedPreferences | Tema dan email terakhir | Hanya nilai tunggal yang sederhana |

Kata sandi tidak pernah disimpan.

## 2. Struktur database (`habits.db`, versi 1)

**Tabel `habits`**

| Kolom | Tipe | Isi |
|---|---|---|
| `id` | TEXT, primary key | Id kebiasaan |
| `name` | TEXT | Nama |
| `category` | TEXT | Jenis, misalnya `belajar` |
| `target_per_week` | INTEGER | 1 sampai 7 |
| `reminder_minutes` | INTEGER, boleh null | Menit sejak 00:00. 07:00 menjadi 420 |
| `deleted` | INTEGER | 1 bila sudah dihapus |
| `synced` | INTEGER | 0 bila belum dikirim ke server |

**Tabel `habit_checks`**

| Kolom | Tipe | Isi |
|---|---|---|
| `habit_id` | TEXT | Id kebiasaan yang dicentang |
| `date` | TEXT | Tanggal, misalnya `2026-12-24` |
| `done` | INTEGER | 1 selesai, 0 belum |
| `synced` | INTEGER | 0 bila belum dikirim ke server |

Primary key-nya gabungan `habit_id` dan `date`, sehingga satu kebiasaan hanya
punya satu catatan per hari.

## 3. Alur data

```
Aplikasi dibuka -> main() membaca SQLite dan SharedPreferences -> runApp()

Tombol ditekan  -> HabitState -> DatabaseHelper menulis ke SQLite
                              -> data di memori diubah
                              -> notifyListeners() -> tampilan berubah
```

Database ditulis lebih dulu. Bila penulisan gagal, tampilan tidak ikut berubah,
jadi pengguna tidak mengira datanya sudah tersimpan.

**Offline-first:** aplikasi selalu membaca dan menulis ke SQLite, jadi tidak
membutuhkan internet. Kolom `synced` dan `deleted` disiapkan untuk pengiriman ke
Firebase. Pengirimannya **belum ada** dan baru dibuat pada Tahap 5.

**Keamanan query:** nilai dikirim lewat `whereArgs`, bukan digabung ke teks SQL.
Nama seperti `Jum'at bersih` tetap aman disimpan.

## 4. Dependencies

| Paket | Kegunaan |
|---|---|
| `sqflite` | Database SQLite di HP |
| `path` | Menyusun lokasi file database |
| `shared_preferences` | Menyimpan pengaturan |
| `sqflite_common_ffi` (dev) | Menjalankan SQLite di komputer saat test |
| `shared_preferences_platform_interface` (dev) | Pengaturan tiruan saat test |

## 5. File yang dibuat atau diubah

| File | Fungsi |
|---|---|
| `lib/storage/database_helper.dart` | Membuat tabel, menambah, membaca, mengubah, menghapus |
| `lib/storage/settings_storage.dart` | Membaca dan menyimpan pengaturan |
| `lib/models/daily_check.dart` | Model catatan harian |
| `lib/models/habit.dart` | Ditambah `toMap` dan `fromMap` |
| `lib/state/habit_state.dart` | Ditambah `load`, dan setiap perubahan ditulis ke SQLite |
| `lib/state/settings_state.dart` | Ditambah `load` dan email terakhir |
| `lib/main.dart` | Membaca data sebelum aplikasi tampil |
| `lib/pages/login_page.dart` | Mengisi email terakhir otomatis |
| `lib/pages/habit_form_page.dart` | Menunggu penyimpanan dan menampilkan pesan bila gagal |
| `lib/pages/habit_detail_page.dart` | Menunggu penghapusan selesai |
| `test/helpers/fake_database.dart` | Database tiruan untuk test tampilan |
| `test/unit/database_helper_test.dart` | Menguji SQLite asli, termasuk buka ulang |

## 6. Menjalankan di VS Code

1. Buka folder `kebiasaanku_v2`.
2. Hentikan aplikasi yang sedang berjalan. Paket baru tidak terbaca lewat hot
   reload.
3. Jalankan `flutter pub get`, lalu tekan **F5** atau jalankan `flutter run`.
4. Jalankan `flutter test` untuk semua pengujian.

## 7. Checklist

- [ ] Kebiasaan dan centang masih ada setelah aplikasi ditutup dan dibuka lagi
- [ ] Kebiasaan yang dihapus tidak muncul lagi
- [ ] Pilihan tema tetap sama
- [ ] Email terakhir terisi, kata sandi tetap kosong
- [ ] Aplikasi tetap berfungsi dalam mode pesawat
- [ ] `flutter analyze` dan `flutter test` lulus
