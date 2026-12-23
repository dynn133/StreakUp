import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'push_service.dart';

/// Token disimpan pada field fcmTokens di dokumen users/{uid}.
///
/// getToken dan onTokenRefresh tetap dipakai walaupun deprecated: penggantinya
/// (register) memakai Installation ID dan mematikan token yang diperlukan untuk
/// mengirim pesan uji dari Firebase Console.
class FirebasePushService implements PushService {
  final _messaging = FirebaseMessaging.instance;
  final _db = FirebaseFirestore.instance;

  StreamSubscription<String>? _refresh;
  String? _uid;
  String? _token;

  @override
  Stream<PushMessage> get messages => FirebaseMessaging.onMessage
      .where((message) => message.notification != null)
      .map(
        (message) => (
          title: message.notification!.title ?? 'KebiasaanKu',
          body: message.notification!.body ?? '',
        ),
      );

  @override
  Future<void> start(String uid) async {
    _uid = uid;
    try {
      final settings = await _messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;
      await _refresh?.cancel();
      // ignore: deprecated_member_use
      _refresh = _messaging.onTokenRefresh.listen((t) => unawaited(_save(t)));
      // ignore: deprecated_member_use
      final token = await _messaging.getToken();
      if (token != null) await _save(token);
    } catch (_) {
      // Misalnya offline; dicoba lagi saat aplikasi dibuka berikutnya.
    }
  }

  Future<void> _save(String token) async {
    final uid = _uid;
    if (uid == null) return;
    _token = token;
    try {
      await _db.collection('users').doc(uid).set({
        'fcmTokens': FieldValue.arrayUnion([token]),
      }, SetOptions(merge: true));
    } catch (_) {
      // Notifikasi bersifat tambahan; aplikasi tetap dapat dipakai.
    }
  }

  @override
  Future<void> stop() async {
    final uid = _uid;
    final token = _token;
    _uid = null;
    _token = null;
    await _refresh?.cancel();
    _refresh = null;
    if (uid == null || token == null) return;
    try {
      await _db
          .collection('users')
          .doc(uid)
          .set({
            'fcmTokens': FieldValue.arrayRemove([token]),
          }, SetOptions(merge: true))
          .timeout(const Duration(seconds: 3));
    } catch (_) {
      // Jangan menahan pengguna untuk keluar walaupun sedang offline.
    }
  }
}
