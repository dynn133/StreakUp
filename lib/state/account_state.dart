import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/cloud_service.dart';
import '../services/messaging_service.dart';
import 'habit_state.dart';

/// Menyimpan pengguna yang sedang masuk.
class AccountState extends ChangeNotifier {
  AccountState(this._auth, this._cloud, this._messaging, this._habits) {
    // asyncMap: kabar berikutnya menunggu kabar sebelumnya selesai diproses.
    _subscription = _auth.userChanges.asyncMap(_onUserChanged).listen(null);
  }

  final AuthService _auth;
  final CloudService _cloud;
  final MessagingService _messaging;
  final HabitState _habits;
  late final StreamSubscription<void> _subscription;

  StreamSubscription<UserProfile?>? _profileChanges;

  AppUser? _user;
  UserProfile? _profile;
  bool _ready = false;

  AppUser? get user => _user;

  /// Username dan umur, atau null bila belum diisi.
  UserProfile? get profile => _profile;

  /// False selama aplikasi masih memeriksa apakah ada sesi yang tersimpan.
  bool get ready => _ready;

  Future<void> _onUserChanged(AppUser? user) async {
    final isNewUser = user != null && user.id != _user?.id;
    if (user == null) {
      _stopProfile();
      _habits.closeUser();
    } else if (isNewUser) {
      // Data dibaca dulu agar Beranda tidak sempat terlihat kosong.
      await _habits.openUser(user.id);
      _watchProfile(user.id);
    }
    _user = user;
    _ready = true;
    notifyListeners();
    if (isNewUser) unawaited(_messaging.start(user.id));
  }

  void _watchProfile(String userId) {
    _stopProfile();
    _profileChanges = _cloud.watchProfile(userId).listen((profile) {
      _profile = profile;
      notifyListeners();
    }, onError: (Object e) => debugPrint('Profil belum terbaca: $e'));
  }

  void _stopProfile() {
    _profileChanges?.cancel();
    _profile = null;
  }

  /// Mengembalikan pesan kesalahan, atau null bila berhasil.
  Future<String?> login(String email, String password) =>
      _errorOf(() => _auth.login(email, password));

  /// Mengembalikan pesan kesalahan, atau null bila berhasil.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required UserProfile profile,
  }) => _errorOf(() async {
    final userId = await _auth.register(
      name: name,
      email: email,
      password: password,
    );
    // Akunnya sudah jadi. Bila profilnya gagal, bisa diisi lagi dari Profil.
    await _saveProfile(userId, profile);
  });

  /// Mengembalikan pesan kesalahan, atau null bila berhasil.
  Future<String?> updateProfile({
    required String name,
    required UserProfile profile,
  }) async {
    final user = _user;
    if (user == null) return 'Kamu belum masuk.';
    if (name != user.name) {
      final error = await _errorOf(() => _auth.updateName(name));
      if (error != null) return error;
    }
    final saved = await _saveProfile(user.id, profile);
    return saved ? null : 'Profil gagal disimpan. Coba lagi nanti.';
  }

  /// Mengembalikan false hanya bila server menolak.
  Future<bool> _saveProfile(String userId, UserProfile profile) async {
    try {
      await _cloud
          .saveProfile(userId, profile)
          .timeout(const Duration(seconds: 5));
    } on TimeoutException {
      // Sedang offline. Firestore menyimpannya di HP lalu mengirimnya nanti.
    } catch (e) {
      debugPrint('Profil belum tersimpan: $e');
      return false;
    }
    return true;
  }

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
    _profileChanges?.cancel();
    super.dispose();
  }
}
