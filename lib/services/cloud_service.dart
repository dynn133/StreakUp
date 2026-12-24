import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/daily_check.dart';
import '../models/habit.dart';
import '../models/user_profile.dart';

typedef _Json = Map<String, dynamic>;

/// Satu-satunya tempat yang berhubungan dengan Cloud Firestore.
///
/// Struktur datanya:
/// - users/{userId}: username, umur, dan token notifikasi
/// - users/{userId}/habits/{habitId}: kebiasaan
/// - users/{userId}/checks/{habitId_tanggal}: centang harian
class CloudService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<_Json> _user(String userId) =>
      _db.collection('users').doc(userId);

  CollectionReference<_Json> _habits(String userId) =>
      _user(userId).collection('habits');

  CollectionReference<_Json> _checks(String userId) =>
      _user(userId).collection('checks');

  // ---------- Membaca secara realtime ----------

  Stream<List<Habit>> watchHabits(String userId) =>
      _watch(_habits(userId), Habit.fromMap);

  Stream<List<DailyCheck>> watchChecks(String userId) =>
      _watch(_checks(userId), DailyCheck.fromMap);

  /// Username dan umur. Data dari cache ikut dipakai agar tampil saat offline.
  Stream<UserProfile?> watchProfile(String userId) =>
      _user(userId).snapshots().map((doc) => UserProfile.fromMap(doc.data()));

  /// True bila data terakhir berasal dari server, false bila dari cache.
  Stream<bool> watchOnline(String userId) =>
      _habits(userId)
          .snapshots(includeMetadataChanges: true)
          .map((snapshot) => !snapshot.metadata.isFromCache)
          .distinct();

  /// Mengirim isi koleksi setiap kali berubah di server. Data dari cache
  /// dilewati karena untuk offline aplikasi memakai SQLite.
  Stream<List<T>> _watch<T extends Object>(
    CollectionReference<_Json> collection,
    T Function(_Json) fromMap,
  ) => collection
      // Dengan ini, kembalinya koneksi juga mengirim kabar.
      .snapshots(includeMetadataChanges: true)
      .where((snapshot) => !snapshot.metadata.isFromCache)
      .map(
        (snapshot) => [for (final doc in snapshot.docs) ?_parse(doc, fromMap)],
      );

  /// Dokumen yang formatnya salah dilewati agar tidak menghentikan yang lain.
  T? _parse<T extends Object>(
    QueryDocumentSnapshot<_Json> doc,
    T Function(_Json) fromMap,
  ) {
    try {
      return fromMap(doc.data());
    } catch (e) {
      debugPrint('Dokumen ${doc.id} dilewati: $e');
      return null;
    }
  }

  // ---------- Menulis ----------

  Future<void> saveHabit(String userId, Habit habit) =>
      _habits(userId).doc(habit.id).set(habit.toMap());

  Future<void> saveCheck(String userId, DailyCheck check) {
    final data = check.toMap();
    return _checks(userId).doc('${data['habit_id']}_${data['date']}').set(data);
  }

  /// Menghapus kebiasaan beserta semua centangnya di server.
  Future<void> deleteHabit(String userId, String habitId) async {
    final checks = await _checks(userId)
        .where('habit_id', isEqualTo: habitId)
        .get(const GetOptions(source: Source.server));
    await Future.wait([for (final doc in checks.docs) doc.reference.delete()]);
    await _habits(userId).doc(habitId).delete();
  }

  // merge: field lain pada dokumen pengguna tidak ikut terhapus.

  Future<void> saveProfile(String userId, UserProfile profile) =>
      _user(userId).set(profile.toMap(), SetOptions(merge: true));

  /// Menyimpan token notifikasi HP ini, atau null saat pengguna keluar.
  Future<void> saveToken(String userId, String? token) =>
      _user(userId).set({'fcm_token': token}, SetOptions(merge: true));
}
