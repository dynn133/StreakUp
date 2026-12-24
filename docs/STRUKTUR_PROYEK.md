# Struktur Proyek

Kondisi per 25 Desember 2026. Folder `lib/` berisi sekitar 4.000 baris Dart,
sedangkan `test/` sekitar 2.000 baris.

## Alur antar bagian

```
pages dan widgets  ->  state  ->  storage   ->  SQLite, SharedPreferences
                             ->  services  ->  Firebase, REST API, alarm Android
```

Beberapa layanan yang tidak menyimpan keadaan dipakai langsung oleh widget lewat
`Provider`: `QuoteRepository`, `CloudService`, dan `ReminderService`.

## `lib/`

| File | Fungsi |
|---|---|
| `lib/main.dart` | Menyiapkan Firebase, `MultiProvider`, dan jadwal pengingat |
| `lib/auth_gate.dart` | Memilih Login atau halaman utama |
| `lib/firebase_options.dart` | Konfigurasi hasil FlutterFire CLI |

**Model**

| File | Fungsi |
|---|---|
| `lib/models/habit.dart` | `Habit` dan `HabitCategory` |
| `lib/models/daily_check.dart` | Centang satu kebiasaan pada satu tanggal |
| `lib/models/quote.dart` | Kutipan dengan `fromJson` dan `toJson` |
| `lib/models/app_user.dart` | Id, nama, dan email dari Authentication |
| `lib/models/user_profile.dart` | Username dan umur dari Firestore |
| `lib/models/reminder.dart` | Pengingat dan jadwalnya |

**State**

| File | Fungsi |
|---|---|
| `lib/state/account_state.dart` | Pengguna, profil, masuk, dan keluar |
| `lib/state/habit_state.dart` | Kebiasaan, centang, streak, dan status sinkronisasi |
| `lib/state/settings_state.dart` | Tema, pengingat, dan email terakhir |

**Services**

| File | Fungsi |
|---|---|
| `lib/services/api_service.dart` | GET dan POST kutipan |
| `lib/services/quote_repository.dart` | Memilih kutipan dari internet atau simpanan |
| `lib/services/auth_service.dart` | Firebase Authentication |
| `lib/services/cloud_service.dart` | Membaca dan menulis Firestore |
| `lib/services/sync_service.dart` | Menyamakan SQLite dengan Firestore |
| `lib/services/messaging_service.dart` | Izin, token, dan pesan FCM |
| `lib/services/reminder_service.dart` | Memasang alarm pengingat di Android |

**Storage**

| File | Fungsi |
|---|---|
| `lib/storage/database_helper.dart` | Semua perintah SQLite |
| `lib/storage/settings_storage.dart` | Semua perintah SharedPreferences |

**Pages**

| File | Fungsi |
|---|---|
| `lib/pages/login_page.dart` | Masuk |
| `lib/pages/register_page.dart` | Daftar |
| `lib/pages/main_page.dart` | Kerangka dengan `BottomNavigationBar` |
| `lib/pages/dashboard_page.dart` | Beranda |
| `lib/pages/habits_page.dart` | Daftar kebiasaan |
| `lib/pages/habit_form_page.dart` | Tambah dan edit kebiasaan |
| `lib/pages/habit_detail_page.dart` | Rincian satu kebiasaan |
| `lib/pages/statistics_page.dart` | Statistik mingguan |
| `lib/pages/profile_page.dart` | Profil dan pengaturan |
| `lib/pages/send_quote_page.dart` | Kirim kutipan |

**Widgets**

| File | Fungsi |
|---|---|
| `lib/widgets/habit_card.dart`, `lib/widgets/habit_list.dart` | Kartu dan daftar kebiasaan |
| `lib/widgets/category_icon.dart` | Ikon jenis kebiasaan |
| `lib/widgets/today_summary_card.dart` | Kemajuan hari ini |
| `lib/widgets/week_checks.dart`, `lib/widgets/week_chart.dart` | Centang dan grafik minggu ini |
| `lib/widgets/number_card.dart` | Kartu satu angka |
| `lib/widgets/quote_card.dart` | Kutipan dengan `FutureBuilder` |
| `lib/widgets/cloud_status_card.dart` | Status sinkronisasi dengan `StreamBuilder` |
| `lib/widgets/profile_header.dart`, `lib/widgets/profile_stats.dart` | Identitas dan statistik pengguna |
| `lib/widgets/profile_fields.dart`, `lib/widgets/edit_profile_dialog.dart` | Isian dan dialog profil |
| `lib/widgets/reminder_tile.dart` | Saklar pengingat dan izinnya |
| `lib/widgets/about_card.dart` | Tentang aplikasi |
| `lib/widgets/auth_layout.dart`, `lib/widgets/password_field.dart` | Tampilan Login dan Daftar |
| `lib/widgets/page_body.dart` | Isi halaman dengan lebar maksimal 600 |
| `lib/widgets/save_or_warn.dart` | Pesan bila gagal menyimpan |

**Theme dan utils**

| File | Fungsi |
|---|---|
| `lib/theme/app_theme.dart` | Tema terang dan gelap |
| `lib/utils/habit_stats.dart` | Streak, minggu, dan jadwal pengingat |
| `lib/utils/date_text.dart` | Teks tanggal, jam, dan sapaan |
| `lib/utils/validators.dart` | Pemeriksa isian form |
| `lib/utils/app_info.dart` | Nama, versi, dan penjelasan aplikasi |

## Folder lain

| Lokasi | Isi |
|---|---|
| `test/unit/` | 53 unit test |
| `test/widget/` | 47 widget test |
| `test/helpers/` | Database dan layanan tiruan |
| `integration_test/app_test.dart` | Alur lengkap di HP |
| `tool/test_rules.js` | Uji Security Rules di emulator |
| `tool/buat_keystore.ps1` | Membuat keystore untuk rilis |
| `firestore.rules` | Security Rules |
| `assets/icon/` | Gambar sumber ikon dan splash |
| `docs/` | Dokumentasi dan bukti pengujian |

## File yang tidak boleh masuk Git

`android/key.properties`, `*.jks`, dan `*.keystore`. Ketiganya sudah ada di
`.gitignore`.

`google-services.json` dan `firebase_options.dart` memang ada di Git. Isinya
penanda aplikasi, bukan kata sandi. Data dilindungi oleh Security Rules.
