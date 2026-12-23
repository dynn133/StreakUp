import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import 'auth_service.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Stream<AppUser?> get userChanges => _auth.authStateChanges().map(
    (user) =>
        user == null ? null : AppUser(uid: user.uid, email: user.email ?? ''),
  );

  @override
  Future<void> signIn(String email, String password) => _guard(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  @override
  Future<void> register(String email, String password) => _guard(
    () =>
        _auth.createUserWithEmailAndPassword(email: email, password: password),
  );

  @override
  Future<void> signOut() => _auth.signOut();

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AuthException(authErrorMessage(e.code));
    }
  }
}

/// Menerjemahkan kode kesalahan Firebase. Email yang tidak terdaftar dan kata
/// sandi yang salah sengaja diberi pesan sama agar tidak membocorkan akun.
String authErrorMessage(String code) => switch (code) {
  'invalid-credential' ||
  'user-not-found' ||
  'wrong-password' => 'Email atau kata sandi salah.',
  'email-already-in-use' => 'Email sudah terdaftar. Silakan masuk.',
  'invalid-email' => 'Format email tidak benar.',
  'weak-password' => 'Kata sandi terlalu lemah.',
  'network-request-failed' => 'Tidak ada koneksi internet.',
  'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
  'operation-not-allowed' =>
    'Login email belum diaktifkan di Firebase Console.',
  _ => 'Terjadi kesalahan ($code). Coba lagi.',
};
