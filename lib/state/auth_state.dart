import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

/// State akun: siapa yang sedang masuk dan status prosesnya.
class AuthState extends ChangeNotifier {
  AuthState(this._service) {
    _subscription = _service.userChanges.listen((user) {
      _user = user;
      _ready = true;
      notifyListeners();
    });
  }

  final AuthService _service;
  late final StreamSubscription<AppUser?> _subscription;

  AppUser? _user;
  bool _ready = false;
  bool _loading = false;
  String? _error;

  AppUser? get user => _user;

  /// False sampai sesi yang tersimpan di perangkat selesai diperiksa.
  bool get ready => _ready;
  bool get isSignedIn => _user != null;
  bool get loading => _loading;
  String? get error => _error;

  Future<bool> signIn(String email, String password) =>
      _run(() => _service.signIn(email, password));

  Future<bool> register(String email, String password) =>
      _run(() => _service.register(email, password));

  Future<void> signOut() => _service.signOut();

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  /// Mengembalikan true bila berhasil.
  Future<bool> _run(Future<void> Function() action) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'Terjadi kesalahan. Coba lagi.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
