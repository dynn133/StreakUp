# StreakUp

Habit tracker Android untuk mahasiswa, dibuat dengan Flutter. Proyek akhir mata
kuliah Pemrograman Mobile, Soal F (KebiasaanKu).

| Nama | NIM |
|---|---|
| Syafaruddin | 241011008 |
| Zahrah Firdauzi | 241011040 |

Program Studi Ilmu Komputer.

## Pembagian tugas

| Syafaruddin | Zahrah Firdauzi |
|---|---|
| Model dan SQLite | Tema, ikon, dan navigasi |
| Offline-first dan sinkronisasi | REST API kutipan |
| Authentication, Firestore, dan Security Rules | SharedPreferences dan halaman Profil |
| Halaman Kebiasaan, Detail, dan form | Halaman Login, Daftar, Beranda, dan Statistik |
| Unit test dan uji Security Rules | Widget test dan integration test |
| Keystore, build, dan rilis | FCM, pengingat, dan bahan presentasi |

Setiap anggota bertanggung jawab memahami dan menjelaskan bagiannya.

## Fitur

- Daftar, masuk, dan profil pengguna dengan username dan umur
- Tambah, edit, hapus, dan centang kebiasaan
- Streak dan statistik mingguan
- Pengingat harian dan notifikasi FCM
- Tetap bisa dipakai tanpa internet, lalu tersinkron sendiri
- Kutipan motivasi dari internet
- Tema terang dan gelap

## Menjalankan

```
flutter pub get
flutter run
```

## Menjalankan test

```
flutter analyze
flutter test
```

Integration test dan tes di HP: [Panduan pengujian](docs/PANDUAN_PENGUJIAN.md)

## Endpoint API

| Metode | Endpoint | Kegunaan |
|---|---|---|
| GET | `https://dummyjson.com/quotes/random` | Mengambil kutipan acak |
| POST | `https://jsonplaceholder.typicode.com/posts` | Mengirim kutipan (server latihan, data tidak disimpan) |

## Struktur data

**Firestore**

| Lokasi | Isi |
|---|---|
| `users/{uid}` | `username`, `age`, `fcm_token` |
| `users/{uid}/habits/{habitId}` | `id`, `name`, `category`, `target_per_week`, `reminder_minutes` |
| `users/{uid}/checks/{habitId_tanggal}` | `habit_id`, `date`, `done` |

**SQLite (`habits.db`, versi 2)**: tabel `habits` dan `habit_checks`. Kolomnya
sama dengan Firestore, ditambah `user_id`, `deleted`, dan `synced`.

## Tahapan

- [x] [Tahap 1: Fondasi proyek](docs/TAHAP_1.md)
- [x] [Tahap 2: Fitur inti](docs/TAHAP_2.md)
- [x] [Tahap 3: Penyimpanan lokal](docs/TAHAP_3.md)
- [x] [Tahap 4: REST API](docs/TAHAP_4.md)
- [x] [Tahap 5: Firebase](docs/TAHAP_5.md)
- [x] [Tahap 6: Testing dan debugging](docs/TAHAP_6.md)
- [ ] Tahap 7: Build dan presentasi

Tambahan: [Peningkatan halaman Profil](docs/PROFIL.md)

## Laporan

- [Laporan progres](docs/LAPORAN_PROGRES.md)
- [Audit fitur](docs/AUDIT_FITUR.md)
- [Struktur proyek](docs/STRUKTUR_PROYEK.md)
- [Catatan perubahan](docs/CATATAN_PERUBAHAN.md)
  
## Panduan singkat

1. (cara daftar atau masuk)
2. (cara menambah kebiasaan)
3. (cara mencentang kebiasaan)
4. (cara melihat streak dan statistik)

