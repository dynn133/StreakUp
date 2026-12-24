import 'dart:async';

import 'package:flutter/foundation.dart';

import '../storage/database_helper.dart';
import 'cloud_service.dart';

/// Keadaan sinkronisasi yang ditampilkan di halaman Profil.
enum SyncStatus { syncing, synced, offline, failed }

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

  // ---------- Status ----------

  final _status = ValueNotifier(SyncStatus.syncing);
  ValueListenable<SyncStatus> get status => _status;

  /// Null selama belum ada kabar dari server.
  bool? _online;
  Timer? _contactTimer;

  /// Koleksi yang belum pernah diterima sejak start(): habits dan checks.
  final Set<Stream<Object?>> _waiting = {};
  bool _working = false;
  bool _receiveFailed = false;
  bool _sendFailed = false;

  /// Baru dianggap synced bila semua data sudah diterima dan terkirim.
  void _updateStatus() {
    if (_online == false) {
      _status.value = SyncStatus.offline;
    } else if (_working) {
      _status.value = SyncStatus.syncing;
    } else if (_receiveFailed || _sendFailed) {
      _status.value = SyncStatus.failed;
    } else if (_online == null || _waiting.isNotEmpty) {
      _status.value = SyncStatus.syncing;
    } else {
      _status.value = SyncStatus.synced;
    }
  }

  void _watchConnection(String userId) {
    _contactTimer = Timer(timeout, () {
      _online ??= false;
      _updateStatus();
    });
    _subscriptions.add(
      _cloud.watchOnline(userId).listen((online) {
        // Data pertama selalu dari cache, jadi belum tentu offline.
        if (!online && _online == null) return;
        _online = online;
        _updateStatus();
      }, onError: _onReceiveError),
    );
  }

  void _onReceiveError(Object error) {
    debugPrint('Sinkronisasi: $error');
    _receiveFailed = true;
    _updateStatus();
  }

  // ---------- Menerima ----------

  /// [onChanged] dipanggil setiap kali isi SQLite berubah karena sinkronisasi.
  void start(String userId, {required Future<void> Function() onChanged}) {
    stop();
    _userId = userId;
    _onChanged = onChanged;
    _online = null;
    _waiting.clear();
    _receiveFailed = false;
    _sendFailed = false;
    _updateStatus();
    _watchConnection(userId);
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
    _contactTimer?.cancel();
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
  }

  void _receive<T>(Stream<T> stream, Future<void> Function(T) merge) {
    final userId = _userId;
    _waiting.add(stream);
    _subscriptions.add(
      // asyncMap: data berikutnya menunggu penggabungan sebelumnya selesai.
      stream
          .asyncMap((data) async {
            if (userId != _userId) return;
            await merge(data);
            await _onChanged?.call();
            if (userId != _userId) return;
            _waiting.remove(stream);
            _online = true;
            _updateStatus();
            // Kabar dari server berarti koneksi ada, jadi sisa data dikirim.
            unawaited(push());
          })
          .listen(null, onError: _onReceiveError),
    );
  }

  // ---------- Mengirim ----------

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
        _sendFailed = false;
      } on TimeoutException {
        // Server tidak menjawab sama sekali.
        _online = false;
      } catch (e) {
        debugPrint('Belum terkirim: $e');
        _sendFailed = true;
      }
      _working = false;
      _updateStatus();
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

    _working = true;
    _updateStatus();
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
