/// Isi notifikasi yang diterima saat aplikasi sedang dibuka.
typedef PushMessage = ({String title, String body});

/// Kontrak notifikasi push, agar halaman dapat diuji tanpa Firebase.
abstract class PushService {
  /// Pesan yang datang saat aplikasi di depan (foreground). Saat aplikasi di
  /// belakang atau tertutup, Android menampilkan notifikasinya sendiri.
  Stream<PushMessage> get messages;

  /// Meminta izin lalu menyimpan token perangkat milik [uid].
  Future<void> start(String uid);

  /// Menghapus token agar perangkat ini tidak lagi menerima notifikasi akun.
  Future<void> stop();
}
