import 'dart:async';

import 'package:flutter/foundation.dart';

import '../storage/database_helper.dart';
import 'cloud_service.dart';

/// Menyamakan SQLite di HP dengan Firestore di server.
///
/// - Kirim: baris dengan synced = 0 dikirim, lalu ditandai synced = 1.
/// - Terima: setiap perubahan di server digabung ke SQLite.
class SyncService {
  SyncService(
    this._db,
    this._cloud, {
    this.timeout = const Duration(seconds: 10),
  });

  final DatabaseHelper _db;
  final CloudService _cloud;

  /// Saat offline, penulisan Firestore tidak pernah selesai. Jadi dibatasi.
  final Duration timeout;

  final List<StreamSubscription<void>> _subscriptions = [];
  String? _userId;
  Future<void> Function()? _onChanged;
  bool _sending = false;
  bool _sendAgain = false;

  /// [onChanged] dipanggil setiap kali isi SQLite berubah karena sinkronisasi.
  void start(String userId, {required Future<void> Function() onChanged}) {
    stop();
    _userId = userId;
    _onChanged = onChanged;
    _receive(
      _cloud.watchHabits(userId),
      (habits) => _db.mergeHabits(userId, habits),
    );
    _receive(_cloud.watchChecks(userId), _db.mergeChecks);
    unawaited(push());
  }

  void stop() {
    _userId = null;
    _onChanged = null;
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
  }

  void _receive<T>(Stream<T> stream, Future<void> Function(T) merge) {
    final userId = _userId;
    _subscriptions.add(
      // asyncMap: data berikutnya menunggu penggabungan sebelumnya selesai.
      stream
          .asyncMap((data) async {
            if (userId != _userId) return;
            await merge(data);
            await _onChanged?.call();
            // Kabar dari server berarti koneksi ada, jadi sisa data dikirim.
            unawaited(push());
          })
          .listen(null, onError: (Object e) => debugPrint('Sinkronisasi: $e')),
    );
  }

  /// Mengirim semua perubahan yang tertunda. Bila gagal, datanya tetap
  /// tertanda belum terkirim dan dicoba lagi pada kesempatan berikutnya.
  Future<void> push() async {
    if (_sending) {
      _sendAgain = true;
      return;
    }
    _sending = true;
    do {
      _sendAgain = false;
      try {
        await _sendPending();
      } catch (e) {
        debugPrint('Belum terkirim: $e');
      }
    } while (_sendAgain);
    _sending = false;
  }

  Future<void> _sendPending() async {
    final userId = _userId;
    if (userId == null) return;
    final habits = await _db.pendingHabits(userId);
    final checks = await _db.pendingChecks(userId);
    final deletes = await _db.pendingDeletes(userId);
    if (habits.isEmpty && checks.isEmpty && deletes.isEmpty) return;

    try {
      // Dikirim bersamaan agar cepat walaupun banyak yang tertunda.
      await Future.wait([
        for (final habit in habits)
          _cloud
              .saveHabit(userId, habit)
              .timeout(timeout)
              .then((_) => _db.markHabitSynced(habit)),
        for (final check in checks)
          _cloud
              .saveCheck(userId, check)
              .timeout(timeout)
              .then((_) => _db.markCheckSynced(check)),
        for (final id in deletes)
          _cloud
              .deleteHabit(userId, id)
              .timeout(timeout)
              .then((_) => _db.purgeHabit(id)),
      ]);
    } finally {
      await _onChanged?.call();
    }
  }
}
