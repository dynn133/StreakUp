const _namaHari = [
  'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu', //
];
const _namaBulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', //
  'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// Membuang jam sehingga dua waktu pada hari yang sama bernilai sama.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Menggeser tanggal. Memakai konstruktor DateTime, bukan Duration, agar
/// tetap benar pada zona waktu yang memiliki daylight saving time.
DateTime addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

/// Hari Senin pada minggu yang memuat [d].
DateTime startOfWeek(DateTime d) => addDays(d, 1 - d.weekday);

/// Format yyyy-MM-dd, dipakai sebagai kunci penyimpanan.
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

String dayName(DateTime d) => _namaHari[d.weekday - 1];

String longDate(DateTime d) =>
    '${dayName(d)}, ${d.day} ${_namaBulan[d.month - 1]} ${d.year}';
