# Tahap 7: Rilis dan presentasi

## 1. Identitas aplikasi

| Bagian | Nilai | Tempat mengubah |
|---|---|---|
| Nama | StreakUp | `AndroidManifest.xml` (`android:label`) |
| Application ID | `com.kebiasaanku.app` | `android/app/build.gradle.kts` |
| Versi | 1.0.1 (versionCode 2) | `pubspec.yaml` (`version`) |
| Ikon | Centang putih di atas warna teal | `assets/icon/` dan `pubspec.yaml` |
| Splash | Logo di latar terang atau gelap | `assets/icon/` dan `pubspec.yaml` |

![Splash](bukti/splash.png)

Setelah mengganti gambar, buat ulang ukurannya:

```
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

Setiap rilis baru wajib menaikkan angka setelah tanda `+` di `version`. Bila versi
1.0.1 diganti, ubah juga `lib/utils/app_info.dart`. Test akan gagal bila berbeda.

## 2. Tanda tangan aplikasi

Android hanya menerima pembaruan aplikasi bila tanda tangannya sama. Karena itu
rilis memakai keystore sendiri, bukan kunci debug.

Buat sekali saja dari folder project (Windows):

```
powershell -ExecutionPolicy Bypass -File tool\buat_keystore.ps1
```

Skrip ini meminta kata sandi, lalu membuat dua file:

| File | Isi | Masuk GitHub? |
|---|---|---|
| `upload-keystore.jks` di folder pengguna Windows | Kunci tanda tangan | Tidak |
| `android/key.properties` | Lokasi keystore dan kata sandinya | Tidak |

Simpan salinan keystore dan kata sandinya di tempat aman. Bila hilang, aplikasi
yang sudah terpasang tidak bisa diperbarui.

Memastikan keduanya diabaikan Git:

```
git check-ignore -v android/key.properties
git status
```

## 3. Membuat APK dan AAB

Periksa dulu, lalu build:

```
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release
```

| Hasil | Lokasi | Kegunaan |
|---|---|---|
| APK | `build/app/outputs/flutter-apk/app-release.apk` | Dipasang langsung di HP |
| AAB | `build/app/outputs/bundle/release/app-release.aab` | Diunggah ke Google Play |

Jangan menjalankan `flutter test` bersamaan dengan build. Test menulis ulang
daftar plugin, sehingga build release bisa gagal karena `integration_test`.

Memeriksa tanda tangan (baris Owner harus berisi `CN=Syafaruddin`, bukan
`Android Debug`):

```
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
```

## 4. Hasil tes versi release

Dites pada 25 Desember 2026 di HP Android 16, dengan Firebase asli. Tabel ini dari
APK percobaan dengan kunci debug. Hasil APK akhir yang bertanda tangan sendiri ada
di [LAPORAN_PROGRES.md](LAPORAN_PROGRES.md) bagian 14.

| Yang dites | Hasil |
|---|---|
| Nama, versi, dan splash | Sesuai |
| Sesi masuk dan data tetap ada | Lulus |
| Tambah dan hapus kebiasaan | Lulus |
| Data tersimpan di server | Lulus |
| Ambil dan kirim kutipan (REST API) | Lulus |
| Pengingat muncul saat aplikasi ditutup | Lulus, tepat waktu |
| Notifikasi FCM saat aplikasi ditutup | Lulus |

## 5. Perbandingan ukuran

| Hasil build | Ukuran |
|---|---|
| APK debug | 179,7 MB |
| APK release | 56,3 MB |
| AAB release | 56,0 MB |

APK debug besar karena membawa alat bantu pengembangan. Versi release
dikompilasi, lalu kode dan gambar yang tidak dipakai dibuang.

## 6. Izin aplikasi

| Izin | Kegunaan |
|---|---|
| `INTERNET`, `ACCESS_NETWORK_STATE` | Firebase dan REST API |
| `POST_NOTIFICATIONS`, `VIBRATE` | Menampilkan notifikasi |
| `USE_EXACT_ALARM`, `SCHEDULE_EXACT_ALARM` | Pengingat tepat waktu |
| `RECEIVE_BOOT_COMPLETED` | Menjadwalkan ulang setelah HP dinyalakan |
| `WAKE_LOCK`, `c2dm.permission.RECEIVE` | Menerima pesan FCM |

## 7. File yang dibuat atau diubah

| File | Fungsi |
|---|---|
| `assets/icon/` | Gambar sumber ikon dan splash |
| `android/app/src/main/res/` | Ikon dan splash untuk setiap ukuran layar |
| `android/app/build.gradle.kts` | Tanda tangan dan pengecilan ukuran |
| `tool/buat_keystore.ps1` | Membuat keystore dan `key.properties` |
| `pubspec.yaml` | Versi, pengaturan ikon dan splash |

Dependency baru, hanya untuk pengembangan: `flutter_launcher_icons` dan
`flutter_native_splash`.

## 8. Checklist

- [x] Nama, ikon, splash, dan versi diatur
- [x] Semua fitur jalan di versi release
- [x] `key.properties` dan `.jks` diabaikan Git
- [x] Keystore dibuat
- [ ] Salinan keystore dan kata sandinya disimpan di tempat aman
- [x] APK dan AAB ditandatangani dengan keystore sendiri
- [x] APK akhir dipasang dan dibuka di HP
- [x] Tag `v1.0.0` diunggah ke GitHub
- [ ] Tag `v1.0.1` (nama StreakUp) diunggah ke GitHub
