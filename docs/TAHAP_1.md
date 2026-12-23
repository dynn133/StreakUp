# Tahap 1: Fondasi proyek

## 1. Analisis kebutuhan

**Pengguna:** mahasiswa yang ingin membangun dan memantau kebiasaan harian.

**Masalah:** niat mudah terlewat karena tidak ada catatan dan pengingat.

| Kebutuhan | Dikerjakan pada |
|---|---|
| Halaman, navigasi, tema, dan Provider | Tahap 1 |
| Tambah, edit, hapus, centang, streak, statistik | Tahap 2 |
| Pengaturan dan data tersimpan, bisa dipakai offline | Tahap 3 |
| Kutipan motivasi dan operasi tulis ke REST API | Tahap 4 |
| Akun, data cloud, sinkronisasi, dan notifikasi | Tahap 5 |
| Pengujian dan debugging | Tahap 6 |
| APK, AAB, dan presentasi | Tahap 7 |

Pengingat harian menurut jam setiap kebiasaan dijadwalkan di HP, sehingga perlu
paket notifikasi lokal. FCM dipakai untuk pesan yang dikirim dari Firebase.

**Yang belum berfungsi pada tahap ini:** tombol Masuk dan Daftar hanya memeriksa
isian form, daftar kebiasaan masih data contoh, dan pilihan tema kembali ke
awal setelah aplikasi ditutup.

## 2. Struktur folder

```
lib/
  main.dart     titik awal aplikasi
  data/         data contoh sementara
  models/       bentuk data
  state/        data bersama (ChangeNotifier) untuk Provider
  theme/        warna dan gaya
  utils/        fungsi pembantu
  pages/        satu file untuk satu halaman
  widgets/      potongan tampilan yang dipakai ulang
  storage/      SharedPreferences dan SQLite, dibuat pada Tahap 3
  services/     REST API dan Firebase, dibuat pada Tahap 4 dan 5
test/
  helpers/      fungsi bantu untuk test
  unit/         test untuk state dan validator
  widget/       test untuk halaman
```

Folder `storage` dan `services` baru dibuat saat ada isinya. Nama folder mengikuti
subbab 14.6 pada soal proyek akhir.

**Cara memakai Provider (modul 7):**

| Cara | Dipakai untuk | Contoh |
|---|---|---|
| `watch` | Tampilan yang ikut semua perubahan | Daftar di Beranda dan Kebiasaan |
| `select` | Tampilan yang ikut satu nilai saja | Tema di `main.dart` |
| `Consumer` | Membangun ulang sebagian kecil halaman | Pilihan tema di Profil |
| `read` | Aksi tombol | Mengganti tema di Profil |

## 3. Dependencies

| Paket | Kegunaan | Dipasang pada |
|---|---|---|
| `provider` | Berbagi data antarhalaman | Tahap 1 |
| `shared_preferences` | Menyimpan pengaturan | Tahap 3 |
| `sqflite`, `path` | Database SQLite | Tahap 3 |
| `http` | REST API | Tahap 4 |
| `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging` | Firebase | Tahap 5 |
| `flutter_local_notifications`, `timezone` | Pengingat harian di HP | Tahap 5 |

Saat ini hanya `provider` yang terpasang, agar tidak ada paket yang menganggur.

## 4. Fungsi setiap file

| File | Fungsi |
|---|---|
| `lib/main.dart` | Memasang Provider dan tema, lalu membuka halaman Login |
| `lib/models/habit.dart` | Bentuk data kebiasaan dan jenisnya (nama, ikon, warna) |
| `lib/data/sample_habits.dart` | Lima kebiasaan contoh, dihapus pada Tahap 2 |
| `lib/state/habit_state.dart` | Menyimpan daftar kebiasaan |
| `lib/state/settings_state.dart` | Menyimpan pilihan tema |
| `lib/theme/app_theme.dart` | Tema Material 3 terang dan gelap |
| `lib/utils/date_text.dart` | Tanggal bahasa Indonesia dan sapaan sesuai jam |
| `lib/utils/validators.dart` | Memeriksa isian nama, email, dan kata sandi |
| `lib/pages/login_page.dart` | Form masuk |
| `lib/pages/register_page.dart` | Form pendaftaran |
| `lib/pages/main_page.dart` | Kerangka utama dengan BottomNavigationBar |
| `lib/pages/dashboard_page.dart` | Sapaan, ringkasan, dan kebiasaan hari ini |
| `lib/pages/habits_page.dart` | Daftar semua kebiasaan |
| `lib/pages/statistics_page.dart` | Kerangka statistik mingguan |
| `lib/pages/profile_page.dart` | Pilihan tema dan tombol keluar dengan konfirmasi |
| `lib/widgets/auth_layout.dart` | Susunan bersama untuk Login dan Register |
| `lib/widgets/password_field.dart` | Kolom kata sandi yang bisa ditampilkan |
| `lib/widgets/page_body.dart` | Isi halaman yang lebarnya dibatasi di layar besar |
| `lib/widgets/habit_card.dart` | Kartu satu kebiasaan |
| `lib/widgets/habit_list.dart` | Daftar kartu atau pesan bila kosong |
| `lib/widgets/today_summary_card.dart` | Kartu kemajuan hari ini |
| `test/helpers/test_app.dart` | Membuka aplikasi dan masuk, dipakai semua widget test |
| `test/unit/habit_state_test.dart` | Menguji jumlah target dan daftar yang terkunci |
| `test/unit/settings_state_test.dart` | Menguji penggantian tema |
| `test/unit/validators_test.dart` | Menguji pemeriksa nama, email, dan kata sandi |
| `test/widget/auth_page_test.dart` | Menguji form Login dan Register |
| `test/widget/main_page_test.dart` | Menguji menu bawah dan layar kecil |
| `test/widget/profile_page_test.dart` | Menguji tema dan dialog Keluar |

## 5. Menjalankan di VS Code

1. Buka folder `kebiasaanku_v2` lewat **File > Open Folder**.
2. Sambungkan HP dengan USB debugging aktif.
3. Pilih HP di pojok kanan bawah VS Code.
4. Buka terminal, lalu jalankan `flutter pub get`.
5. Tekan **F5**, atau jalankan `flutter run`.

Untuk mencoba masuk, isi email berformat benar, misalnya `a@contoh.com`, dan kata
sandi bebas minimal 6 karakter. Jangan memakai kata sandi asli.

## 6. Checklist

- [ ] Aplikasi terbuka di halaman Login
- [ ] Tombol Masuk dengan form kosong memunculkan pesan kesalahan
- [ ] Halaman Daftar terbuka dan bisa kembali
- [ ] Setelah masuk, Beranda menampilkan lima kebiasaan contoh
- [ ] Empat menu bawah membuka halaman yang sesuai
- [ ] Pilihan tema Terang dan Gelap langsung mengubah tampilan
- [ ] Tombol Keluar memunculkan dialog konfirmasi
- [ ] Batal tetap di Profil, sedangkan Keluar kembali ke Login
- [ ] `flutter analyze` menampilkan "No issues found!"
- [ ] `flutter test` menampilkan "All tests passed!"
