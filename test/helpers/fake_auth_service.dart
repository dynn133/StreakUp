import 'dart:async';

import 'package:kebiasaanku/models/app_user.dart';
import 'package:kebiasaanku/services/auth_service.dart';

class FakeAuthService implements AuthService {
  FakeAuthService({this.error, this.current});

  /// Bila diisi, semua percobaan masuk gagal dengan pesan ini.
  final String? error;

  /// Sesi yang sudah ada sebelum aplikasi dibuka.
  AppUser? current;

  final _changes = StreamController<AppUser?>.broadcast();

  @override
  Stream<AppUser?> get userChanges async* {
    yield current;
    yield* _changes.stream;
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (error case final message?) throw AuthException(message);
    _changes.add(current = AppUser(uid: 'uid-$email', email: email));
  }

  @override
  Future<void> register(String email, String password) =>
      signIn(email, password);

  @override
  Future<void> signOut() async => _changes.add(current = null);
}
