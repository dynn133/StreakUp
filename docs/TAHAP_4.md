# Tahap 4: REST API

## 1. Penjelasan fitur

| Fitur | Metode | Endpoint | Status berhasil |
|---|---|---|---|
| Kutipan motivasi di Beranda | GET | `https://dummyjson.com/quotes/random` | 200 |
| Kirim kutipan | POST | `https://jsonplaceholder.typicode.com/posts` | 201 |

Kedua API ini tidak membutuhkan kunci. JSONPlaceholder adalah server latihan: ia
membalas 201, tetapi datanya tidak benar-benar disimpan. Hal ini juga ditulis di
halaman Kirim kutipan. DummyJSON tidak dipakai untuk mengirim karena tidak
menyediakan endpoint untuk menambah kutipan (membalas 404).

Kutipan dari DummyJSON berbahasa Inggris.

## 2. Kondisi yang ditangani

| Kondisi | Yang terlihat |
|---|---|
| Loading | Lingkaran berputar di kartu kutipan |
| Berhasil | Kutipan dan penulisnya |
| Kosong | "Belum ada kutipan." |
| Offline, ada simpanan | Kutipan terakhir dan keterangan bahwa yang baru gagal dimuat |
| Offline, belum ada simpanan | "Kutipan gagal dimuat. Tidak bisa terhubung ke internet." |
| Lebih dari 10 detik | "Server terlalu lama merespons." |
| Status selain 200 atau 201 | "Server bermasalah (500)." |
| Isi jawaban rusak | "Data dari server tidak bisa dibaca." |
| Gagal mengirim | Pesan gagal, dan isian form tetap ada |

## 3. Alur data

```
QuoteCard (FutureBuilder)
  -> QuoteRepository.current()
       -> ApiService.fetchQuote()                  internet
            berhasil -> simpan ke SharedPreferences -> tampilkan
            gagal    -> baca kutipan terakhir       -> tampilkan
```

- `Future` dibuat di `initState`, bukan di `build()`. Bila dibuat di `build()`,
  request baru terkirim setiap kali tampilan digambar ulang.
- `QuoteRepository` mengingat hasilnya, jadi berpindah menu tidak mengirim
  request baru.
- Widget tidak pernah memanggil `http` langsung. Semua lewat `ApiService`.

## 4. Dependencies

| Paket | Kegunaan |
|---|---|
| `http` | Mengirim request GET dan POST |

Izin `INTERNET` ditambahkan di `android/app/src/main/AndroidManifest.xml`. Tanpa
izin ini, API jalan saat debug tetapi gagal pada APK release.

## 5. File yang dibuat atau diubah

| File | Fungsi |
|---|---|
| `lib/models/quote.dart` | Model kutipan dengan `fromJson` dan `toJson` |
| `lib/services/api_service.dart` | GET, POST, timeout, dan pesan error |
| `lib/services/quote_repository.dart` | Menggabungkan internet dan simpanan HP |
| `lib/widgets/quote_card.dart` | Kartu kutipan dengan `FutureBuilder` |
| `lib/pages/send_quote_page.dart` | Form kirim kutipan |
| `lib/storage/settings_storage.dart` | Ditambah kutipan terakhir |
| `lib/pages/dashboard_page.dart` | Menampilkan kartu kutipan |
| `lib/main.dart` | Memasang `QuoteRepository` |
| `test/unit/quote_test.dart` | Menguji API dan kondisi offline |
| `test/widget/quote_test.dart` | Menguji tampilan setiap kondisi |

Test memakai server tiruan (`MockClient`), jadi hasilnya tidak tergantung
internet.

## 6. Menjalankan di VS Code

1. Hentikan aplikasi yang sedang berjalan karena ada paket dan izin baru.
2. Jalankan `flutter pub get`, lalu tekan **F5** atau jalankan `flutter run`.
3. Jalankan `flutter test` untuk semua pengujian.

## 7. Checklist

- [ ] Kutipan tampil di Beranda
- [ ] Tombol Kutipan lain mengganti kutipan
- [ ] Mode pesawat: kutipan terakhir tetap tampil
- [ ] Mode pesawat: kirim kutipan memunculkan pesan gagal, isian tidak hilang
- [ ] Kutipan yang berhasil dikirim tampil di Beranda
- [ ] `flutter analyze` dan `flutter test` lulus
