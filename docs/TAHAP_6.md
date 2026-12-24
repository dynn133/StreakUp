# Tahap 6: Testing dan debugging

Semua hasil di dokumen ini diambil pada 25 Desember 2026. Tes di perangkat
memakai HP Android 16 dengan layar 120 Hz, bukan emulator.

## 1. Hasil pengujian

| Jenis | Syarat | Jumlah | Hasil |
|---|---|---|---|
| Analisis kode (`flutter analyze`) | Bersih | - | Tidak ada masalah |
| Unit test | 8 | 39 | Lulus semua |
| Widget test | 4 | 27 | Lulus semua |
| Integration test di HP | 1 | 1 | Lulus |

Cakupan kode dari unit dan widget test: **86,1%** (1034 dari 1201 baris).
Yang belum tercakup terutama file yang memanggil Firebase dan notifikasi
langsung, karena test memakai penggantinya (fake). Bagian itu diuji langsung di
HP pada Tahap 5.

## 2. Apa yang diuji integration test

`integration_test/app_test.dart` menjalankan satu alur penuh di HP:

```
Daftar -> tambah kebiasaan -> centang -> tutup -> buka lagi -> data masih ada
       -> data ada di server -> keluar
```

SQLite dan sinkronisasinya sungguhan. Akun dan servernya tiruan, dan databasenya
di folder sementara, jadi data asli tidak tersentuh.

## 3. Bug yang ditemukan dan diperbaiki

**Centang kemarin tampil sebagai centang hari ini.**

- **Gejala:** aplikasi ditinggal di belakang layar sampai hari berganti. Saat
  dibuka lagi, Beranda masih menampilkan "1 dari 1 selesai" milik kemarin.
- **Cara menemukan:** membaca kode, lalu dibuktikan dengan
  `test/widget/new_day_test.dart`. Sebelum diperbaiki, test ini gagal.
- **Penyebab:** tampilan hanya dibangun ulang bila datanya berubah, sedangkan
  pergantian hari tidak mengubah data.
- **Perbaikan:** `MainPage` memakai `AppLifecycleListener`. Saat aplikasi dibuka
  lagi, `HabitState.refreshToday()` memperbarui tampilan.

**Integration test gagal menekan tombol Daftar.**

- **Penyebab:** keyboard HP muncul dan menggeser tombol. Aplikasinya sendiri
  tidak bermasalah.
- **Perbaikan:** test menutup keyboard dulu sebelum menekan tombol.

## 4. Temuan Flutter DevTools

### Inspector (mode debug)

![Inspector](bukti/devtools_inspector.jpg)

`Row` di kartu ringkasan berukuran 316,7 x 64 dengan padding 20 di setiap sisi.
Teksnya dibungkus `Expanded`, sehingga mengambil sisa lebar dan tidak meluber.

### Performance (mode profile)

![Performance](bukti/devtools_performance.jpg)

| Kegiatan | Jumlah frame | Frame di atas 16 ms | Frame di atas 8,3 ms |
|---|---|---|---|
| Pindah halaman, putaran pertama | 280 | 2 | 17 |
| Pindah halaman, putaran kedua | 287 | 0 | 8 |
| Menggulir Beranda | 432 | 0 | 1 |

- Dua frame lambat (23,9 ms dan 19,7 ms) terjadi saat halaman Kebiasaan dan
  Statistik dibuka pertama kali. Pada putaran kedua tidak terulang.
- Batas 8,3 ms berlaku untuk layar 120 Hz, sedangkan 16 ms untuk layar 60 Hz.
- Frame pada foto lambat di tahap raster (9,4 ms), bukan di build (0,7 ms).

Kesimpulan: tidak perlu optimasi tambahan.

### Memory (mode profile)

![Memory](bukti/devtools_memory.jpg)

Empat halaman dibuka bergantian, 16 kali pindah halaman setiap putaran:

| Putaran | Sebelum GC | Sesudah GC |
|---|---|---|
| Awal | - | 13,8 MB |
| 1 | 26,4 MB | 13,8 MB |
| 2 | 15,8 MB | 14,7 MB |
| 3 | 23,3 MB | 14,6 MB |
| 4 | 15,7 MB | 14,7 MB |

Memori turun lagi setelah GC dan tidak terus naik, jadi tidak terlihat tanda
memory leak.

### Network (mode debug)

![Network](bukti/devtools_network.jpg)

| Method | URL | Status | Durasi |
|---|---|---|---|
| GET | `https://dummyjson.com/quotes/random` | 200 | 483 ms |
| POST | `https://jsonplaceholder.typicode.com/posts` | 201 | 968 ms |

Lalu lintas Firestore tidak tampil di panel ini karena tidak memakai HTTP dari
Dart.

## 5. File yang dibuat atau diubah

| File | Fungsi |
|---|---|
| `integration_test/app_test.dart` | Menguji alur utama di HP |
| `test/widget/new_day_test.dart` | Menguji pergantian hari |
| `lib/state/habit_state.dart` | Ditambah `refreshToday()` |
| `lib/pages/main_page.dart` | Memperbarui tampilan saat aplikasi dibuka lagi |
| `docs/bukti/` | Tangkapan layar untuk laporan |

Dependency baru: `integration_test` (bawaan Flutter SDK, hanya untuk pengujian).

## 6. Menjalankan

```
flutter analyze
flutter test
flutter test --coverage
flutter test integration_test/app_test.dart -d ID_HP --no-uninstall
```

`ID_HP` dilihat dengan `flutter devices`. Jangan lupa `--no-uninstall`. Tanpa
itu, Flutter menghapus aplikasi dari HP setelah test, termasuk sesi login dan
data yang belum terkirim ke server.

Setelah integration test, jalankan `flutter run` lagi agar HP memakai aplikasi
yang biasa.

Membuka DevTools: jalankan `flutter run --profile` (Performance dan Memory) atau
`flutter run` (Inspector dan Network), lalu buka tautan DevTools di terminal.
Console DevTools bisa menampilkan token FCM, jadi kosongkan sebelum difoto.

## 7. Checklist

- [x] `flutter analyze` bersih
- [x] Minimal 8 unit test, 4 widget test, dan 1 integration test lulus
- [x] Empat panel DevTools dicatat dan difoto
- [ ] Rules Playground (sisa Tahap 5)
- [ ] Foto panel notifikasi FCM (sisa Tahap 5)
