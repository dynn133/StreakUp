import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/messaging_service.dart';
import 'habit_state.dart';

/// Menyimpan pengguna yang sedang masuk.
class AccountState extends ChangeNotifier {
  AccountState(this._auth, this._messaging, this._habits) {
    // asyncMap: kabar berikutnya menunggu kabar sebelumnya selesai diproses.
    _subscription = _auth.userChanges.asyncMap(_onUserChanged).listen(null);
  }

  final AuthService _auth;
  final MessagingService _messaging;
  final HabitState _habits;
  late final StreamSubscription<void> _subscription;

  AppUser? _user;
  bool _ready = false;

  AppUser? get user => _user;

  /// False selama aplikasi masih memeriksa apakah ada sesi yang tersimpan.
  bool get ready => _ready;

  Future<void> _onUserChanged(AppUser? user) async {
    final isNewUser = user != null && user.id != _user?.id;
    if (user == null) {
      _habits.closeUser();
    } else if (isNewUser) {
      // Data dibaca dulu agar Beranda tidak sempat terlihat kosong.
      await _habits.openUser(user.id);
    }
    _user = user;
    _ready = true;
    notifyListeners();
    if (isNewUser) unawaited(_messaging.start(user.id));
  }

  /// Mengembalikan pesan kesalahan, atau null bila berhasil.
  Future<String?> login(String email, String password) =>
      _errorOf(() => _auth.login(email, password));

  /// Mengembalikan pesan kesalahan, atau null bila berhasil.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) => _errorOf(
    () => _auth.register(name: name, email: email, password: password),
  );

  Future<String?> _errorOf(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } on AuthException catch (error) {
      return error.message;
    }
  }

  Future<void> logout() async {
    // Token dihapus selagi pengguna masih punya izin menulis ke server.
    await _messaging.stop();
    await _auth.logout();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
