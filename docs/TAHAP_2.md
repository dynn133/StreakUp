# Tahap 2: Fitur inti

## 1. Penjelasan fitur

| Fitur | Cara kerja |
|---|---|
| Tambah dan edit | Memakai satu halaman form yang sama |
| Hapus | Ada dialog konfirmasi, centangnya ikut terhapus |
| Centang harian | Lingkaran di kartu untuk hari ini |
| Centang menyusul | Lewat halaman detail, hanya untuk minggu ini dan bukan hari esok |
| Streak | Jumlah hari berturut-turut yang dicentang |
| Statistik mingguan | Senin sampai Minggu: jumlah per hari dan target per kebiasaan |

**Aturan streak:** bila hari ini belum dicentang, hitungan dimulai dari kemarin.
Streak baru putus bila ada satu hari penuh yang terlewat, termasuk untuk
kebiasaan yang targetnya kurang dari 7 hari per minggu.

**Mengirim object antarhalaman:** `HabitCard` mengirim object `Habit` ke
`HabitDetailPage` lewat constructor, lalu halaman detail mengirimnya ke
`HabitFormPage` untuk diedit.

**Yang belum berfungsi pada tahap ini:**
- Data masih di memori, jadi hilang saat aplikasi ditutup (Tahap 3).
- Jam pengingat baru dicatat dan belum memunculkan notifikasi (Tahap 5).

## 2. Alur data

```
Tombol ditekan -> context.read<HabitState>() mengubah data
               -> notifyListeners()
               -> halaman yang memakai context.watch digambar ulang
```

Karena sumber datanya satu, centang di Beranda langsung mengubah Detail dan
Statistik.

## 3. Dependencies

Tidak ada paket baru. Grafik dibuat dari widget Flutter biasa.

## 4. File yang dibuat atau diubah

| File | Fungsi |
|---|---|
| `lib/state/habit_state.dart` | Tambah, edit, hapus, centang, dan membaca hasilnya |
| `lib/utils/habit_stats.dart` | Menghitung streak dan tanggal dalam seminggu |
| `lib/utils/date_text.dart` | Ditambah nama hari dan format jam |
| `lib/pages/habit_form_page.dart` | Form tambah dan edit |
| `lib/pages/habit_detail_page.dart` | Rincian, centang seminggu, edit, dan hapus |
| `lib/pages/dashboard_page.dart` | Ringkasan hari ini memakai data asli |
| `lib/pages/habits_page.dart` | Ditambah tombol Tambah |
| `lib/pages/statistics_page.dart` | Angka, grafik, dan target mingguan |
| `lib/widgets/habit_card.dart` | Kartu dengan tombol centang |
| `lib/widgets/habit_list.dart` | Daftar kartu atau ajakan menambah |
| `lib/widgets/category_icon.dart` | Ikon jenis kebiasaan |
| `lib/widgets/number_card.dart` | Kartu satu angka |
| `lib/widgets/week_checks.dart` | Tujuh tombol centang minggu ini |
| `lib/widgets/week_chart.dart` | Grafik batang per hari |
| `test/unit/habit_stats_test.dart` | Menguji streak dan pergantian tahun |
| `test/unit/habit_state_test.dart` | Menguji perubahan data dan centang |
| `test/widget/habit_pages_test.dart` | Menguji form, detail, centang, dan hapus |

`lib/data/sample_habits.dart` dihapus karena pengguna sudah bisa mengisi sendiri.

## 5. Menjalankan di VS Code

1. Buka folder `kebiasaanku_v2`, bukan `kebiasaanku`.
2. Sambungkan HP, lalu tekan **F5** atau jalankan `flutter run`.
3. Jalankan `flutter test` untuk semua pengujian.

## 6. Checklist

- [ ] Menambah kebiasaan, dan nama kosong ditolak
- [ ] Mencentang di Beranda mengubah angka kemajuan
- [ ] Mencentang hari sebelumnya di Detail menambah streak
- [ ] Hari esok tidak bisa dicentang
- [ ] Mengedit nama tidak menghilangkan centang
- [ ] Hapus memunculkan dialog konfirmasi
- [ ] Statistik sesuai dengan centang
- [ ] `flutter analyze` dan `flutter test` lulus
