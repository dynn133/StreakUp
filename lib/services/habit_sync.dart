import 'dart:async';

import '../storage/habit_storage.dart';
import 'habit_cloud.dart';

/// Sinkronisasi dua arah antara SQLite dan Firestore untuk satu pengguna.
///
/// - Kirim: baris kotor di SQLite dikirim, lalu tandanya dihapus.
/// - Terima: isi server digabung ke SQLite setiap kali berubah.
///
/// Kabar pertama dari server setelah offline juga memicu pengiriman, sehingga
/// perubahan offline terkirim sendiri ketika koneksi kembali.
class HabitSync {
  HabitSync(
    this._storage,
    this._cloud, {
    this.timeout = const Duration(seconds: 10),
  });

  final HabitStorage _storage;
  final HabitCloud _cloud;

  /// Penulisan Firestore tidak pernah selesai selama offline, jadi dibatasi.
  final Duration timeout;

  final List<StreamSubscription<void>> _subscriptions = [];
  String? _uid;
  bool _pushing = false;
  bool _pushAgain = false;

  /// [onMerged] dipanggil setelah data server masuk ke SQLite.
  void start(String uid, Future<void> Function() onMerged) {
    stop();
    _uid = uid;

    void listen<T>(Stream<T> stream, Future<void> Function(T) merge) {
      _subscriptions.add(
        // asyncMap menjaga penggabungan berjalan berurutan.
        stream
            .asyncMap((data) async {
              if (uid != _uid) return;
              await merge(data);
              if (uid != _uid) return;
              await onMerged();
              unawaited(push());
            })
            .listen(null, onError: (_) {}),
      );
    }

    listen(_cloud.watchHabits(uid), (d) => _storage.mergeHabits(uid, d));
    listen(_cloud.watchLogs(uid), _storage.mergeLogs);
    unawaited(push());
  }

  void stop() {
    _uid = null;
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
  }

  /// Mengirim semua perubahan yang tertunda. Kegagalan tidak dilempar karena
  /// datanya tetap kotor dan akan dicoba lagi.
  Future<void> push() async {
    if (_pushing) {
      _pushAgain = true;
      return;
    }
    _pushing = true;
    do {
      _pushAgain = false;
      try {
        await _pushOnce();
      } catch (_) {
        // Offline atau ditolak server; menunggu pemicu berikutnya.
      }
    } while (_pushAgain);
    _pushing = false;
  }

  Future<void> _pushOnce() async {
    final uid = _uid;
    if (uid == null) return;
    final changes = await _storage.pendingChanges(uid);
    // Dikirim bersamaan agar cepat walaupun banyak perubahan tertunda.
    await Future.wait([
      for (final habit in changes.habits)
        _cloud
            .saveHabit(uid, habit)
            .timeout(timeout)
            .then((_) => _storage.markHabitSynced(habit)),
      for (final log in changes.logs)
        _cloud
            .saveLog(uid, log)
            .timeout(timeout)
            .then((_) => _storage.markLogSynced(log)),
      for (final MapEntry(key: id, value: logs) in changes.deleted.entries)
        _cloud
            .deleteHabit(uid, id, logs)
            .timeout(timeout)
            .then((_) => _storage.purgeHabit(id)),
    ]);
  }
}
