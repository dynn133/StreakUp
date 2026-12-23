import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'cloud_service.dart';

/// Izin dan token notifikasi Firebase Cloud Messaging (FCM).
class MessagingService {
  MessagingService(this._cloud);

  final CloudService _cloud;
  StreamSubscription<String>? _tokenChanges;
  String? _userId;

  /// Judul dan isi pesan yang datang saat aplikasi sedang dibuka. Saat
  /// aplikasi tidak dibuka, Android yang menampilkan notifikasinya.
  Stream<String> get foregroundMessages => FirebaseMessaging.onMessage
      .where((message) => message.notification != null)
      .map((message) {
        final notification = message.notification!;
        return '${notification.title ?? 'KebiasaanKu'}\n'
            '${notification.body ?? ''}';
      });

  // getToken dan onTokenRefresh tetap dipakai karena token inilah yang
  // dibutuhkan untuk mengirim pesan uji dari Firebase Console.
  // ignore_for_file: deprecated_member_use

  /// Meminta izin notifikasi lalu menyimpan token milik HP ini.
  Future<void> start(String userId) async {
    _userId = userId;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      await _tokenChanges?.cancel();
      _tokenChanges = messaging.onTokenRefresh.listen(_save);
      final token = await messaging.getToken();
      if (token != null) await _save(token);
    } catch (e) {
      // Notifikasi hanya tambahan, jadi aplikasi tetap bisa dipakai.
      debugPrint('Notifikasi belum siap: $e');
    }
  }

  Future<void> _save(String token) async {
    final userId = _userId;
    if (userId == null) return;
    // Hanya tampil saat debug, untuk disalin ke Firebase Console.
    if (kDebugMode) debugPrint('Token FCM: $token');
    await _cloud.saveToken(userId, token);
  }

  /// Menghapus token agar HP ini tidak lagi menerima pesan akun tersebut.
  Future<void> stop() async {
    final userId = _userId;
    _userId = null;
    await _tokenChanges?.cancel();
    if (userId == null) return;
    try {
      await _cloud.saveToken(userId, null).timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('Token belum terhapus: $e');
    }
  }
}
