# KebiasaanKu

Habit tracker Android untuk mahasiswa, dibuat dengan Flutter. Proyek akhir mata
kuliah Pemrograman Mobile.

| Nama | NIM |
|---|---|
| Syafaruddin | 241011008 |
| Zahrah Firdauzi | 241011040 |

## Menjalankan

```
flutter pub get
flutter run
```

## Endpoint API

| Metode | Endpoint | Kegunaan |
|---|---|---|
| GET | `https://dummyjson.com/quotes/random` | Mengambil kutipan acak |
| POST | `https://jsonplaceholder.typicode.com/posts` | Mengirim kutipan (server latihan, data tidak disimpan) |

## Struktur data

**Firestore**

| Lokasi | Isi |
|---|---|
| `users/{uid}` | `fcm_token` |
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
- [ ] Tahap 6: Testing dan debugging
- [ ] Tahap 7: Build dan presentasi

## Alat bantu AI

Kode dan dokumentasi disusun dengan bantuan Claude (Anthropic).
