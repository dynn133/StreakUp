import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/habit.dart';
import '../models/habit_log.dart';
import '../utils/date_helper.dart';
import 'habit_cloud.dart';

/// Struktur: users/{uid}/habits/{idKebiasaan} dan
/// users/{uid}/logs/{idKebiasaan_tanggal}.
class FirestoreHabitCloud implements HabitCloud {
  FirestoreHabitCloud({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  /// Batas aman jumlah operasi dalam satu batch Firestore.
  static const _batchSize = 400;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _habits(String uid) =>
      _db.collection('users').doc(uid).collection('habits');

  CollectionReference<Map<String, dynamic>> _logs(String uid) =>
      _db.collection('users').doc(uid).collection('logs');

  String _logId(HabitLog log) => '${log.habitId}_${dateKey(log.date)}';

  @override
  Stream<List<Habit>> watchHabits(String uid) =>
      _watch(_habits(uid), Habit.fromJson);

  @override
  Stream<List<HabitLog>> watchLogs(String uid) =>
      _watch(_logs(uid), HabitLog.fromJson);

  /// includeMetadataChanges diperlukan agar ada kabar saat koneksi kembali
  /// walaupun isi datanya tidak berubah.
  Stream<List<T>> _watch<T>(
    CollectionReference<Map<String, dynamic>> collection,
    T Function(Map<String, dynamic>) fromJson,
  ) => collection
      .snapshots(includeMetadataChanges: true)
      .where((snapshot) => !snapshot.metadata.isFromCache)
      .map((snapshot) => [for (final d in snapshot.docs) fromJson(d.data())]);

  @override
  Future<void> saveHabit(String uid, Habit habit) =>
      _habits(uid).doc(habit.id).set(habit.toJson());

  @override
  Future<void> saveLog(String uid, HabitLog log) =>
      _logs(uid).doc(_logId(log)).set(log.toJson());

  @override
  Future<void> deleteHabit(String uid, String id, List<HabitLog> logs) async {
    for (var i = 0; i < logs.length; i += _batchSize) {
      final batch = _db.batch();
      for (final log in logs.skip(i).take(_batchSize)) {
        batch.delete(_logs(uid).doc(_logId(log)));
      }
      await batch.commit();
    }
    await _habits(uid).doc(id).delete();
  }
}
