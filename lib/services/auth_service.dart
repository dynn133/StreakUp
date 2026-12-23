import '../models/app_user.dart';

/// Kesalahan akun dengan pesan yang siap ditampilkan ke pengguna.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;
}

/// Kontrak layanan akun, agar state dan halaman dapat diuji tanpa Firebase.
abstract class AuthService {
  /// Memancarkan pengguna saat ini, lalu setiap kali berubah.
  /// Nilai null berarti belum ada yang masuk.
  Stream<AppUser?> get userChanges;

  Future<void> signIn(String email, String password);
  Future<void> register(String email, String password);
  Future<void> signOut();
}
