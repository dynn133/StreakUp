import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

/// Kesalahan masuk atau daftar dengan pesan yang siap ditampilkan.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;
}

/// Satu-satunya tempat yang berhubungan dengan Firebase Authentication.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Mengirim kabar setiap kali pengguna masuk, keluar, atau namanya berubah.
  /// Isinya null bila tidak ada yang masuk.
  Stream<AppUser?> get userChanges => _auth.userChanges().map(
    (user) => user == null
        ? null
        : AppUser(
            id: user.uid,
            name: user.displayName ?? 'Pengguna',
            email: user.email ?? '',
          ),
  );

  Future<void> login(String email, String password) => _run(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) => _run(() async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await result.user?.updateDisplayName(name);
  });

  Future<void> logout() => _auth.signOut();

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (error) {
      throw AuthException(messageFor(error.code));
    }
  }

  /// Mengubah kode error Firebase menjadi kalimat yang mudah dipahami.
  static String messageFor(String code) => switch (code) {
    'email-already-in-use' => 'Email sudah terdaftar.',
    'invalid-email' => 'Format email tidak benar.',
    'weak-password' => 'Kata sandi terlalu lemah.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'Email atau kata sandi salah.',
    'network-request-failed' => 'Tidak ada koneksi internet.',
    'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
    _ => 'Terjadi kesalahan ($code).',
  };
}
