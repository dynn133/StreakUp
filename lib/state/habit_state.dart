import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../models/habit_log.dart';
import '../services/api_service.dart';
import '../services/habit_sync.dart';
import '../storage/habit_storage.dart';
import '../utils/date_helper.dart';

/// State fitur utama: daftar kebiasaan dan centang hariannya.
///
/// Pola offline-first: perubahan langsung tampil dan disimpan ke SQLite, lalu
/// [HabitSync] menyamakannya dengan Firestore. Kebiasaan baru juga dikirim ke
/// API simulasi; yang gagal tetap di antrean [pendingCount] dan dikirim lagi
/// lewat [sendPending].
class HabitState extends ChangeNotifier {
  /// [now] dapat diganti pada test agar tanggal hari ini bisa ditentukan.
  HabitState(this._storage, this._api, this._sync, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final HabitStorage _storage;
  final ApiService _api;
  final HabitSync _sync;
  final DateTime Function() _now;

  final List<Habit> _habits = [];

  /// Kunci: "idKebiasaan|yyyy-MM-dd".
  final Map<String, HabitLog> _logs = {};
  final Set<String> _pending = {};
  String? _user;
  int _sequence = 0;

  /// Bertambah setiap ada perubahan dari pengguna; lihat [_load].
  int _revision = 0;
  bool _loading = false;
  bool _sending = false;
  bool _disposed = false;
  String? _error;

  List<Habit> get habits => List.unmodifiable(_habits);
  DateTime get today => dateOnly(_now());
  bool get loading => _loading;
  bool get sending => _sending;
  String? get error => _error;

  /// Jumlah kebiasaan yang belum terkirim ke API.
  int get pendingCount => _pending.length;

  /// Mengganti akun lalu memuat datanya dari SQLite.
  /// Tidak memanggil notifyListeners secara langsung karena dijalankan saat
  /// provider sedang dibangun; pemberitahuan menyusul setelah data dimuat.
  void setUser(String? user) {
    if (user == _user) return;
    _user = user;
    _clear();
    _loading = user != null;
    if (user == null) {
      _sync.stop();
    } else {
      unawaited(_start(user));
    }
  }

  Future<void> _start(String user) async {
    await _load(user);
    if (user != _user || _disposed) return;
    _sync.start(user, () => _load(user));
    await sendPending();
  }

  Future<void> _load(String user) async {
    try {
      late HabitData data;
      int revision;
      do {
        // Bila pengguna mengubah data saat memuat, hasilnya sudah usang.
        revision = _revision;
        data = await _storage.load(user);
      } while (revision != _revision);
      if (user != _user) return; // Akun sudah berganti saat memuat.
      _clear();
      _habits.addAll(data.habits);
      for (final log in data.logs) {
        _logs[_logKey(log.habitId, log.date)] = log;
      }
      _pending.addAll(data.unsentIds);
    } catch (_) {
      if (user != _user) return;
      _error = 'Data gagal dimuat dari perangkat.';
    }
    _loading = false;
    _notify();
  }

  void _clear() {
    _habits.clear();
    _logs.clear();
    _pending.clear();
    _error = null;
  }

  Habit? findById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  Future<void> addHabit({
    required String name,
    required int targetPerWeek,
    int? reminderMinutes,
  }) async {
    final user = _user;
    if (user == null) return;
    final habit = Habit(
      id: '${_now().microsecondsSinceEpoch}-${_sequence++}',
      name: name,
      targetPerWeek: targetPerWeek,
      reminderMinutes: reminderMinutes,
    );
    _habits.add(habit);
    final saved = await _save(() => _storage.insertHabit(user, habit));
    if (!saved || user != _user || findById(habit.id) == null) return;
    _pending.add(habit.id);
    _notify();
    await sendPending();
  }

  Future<void> updateHabit(Habit habit) async {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index == -1) return;
    _habits[index] = habit;
    await _save(() => _storage.updateHabit(habit));
  }

  Future<void> deleteHabit(String id) async {
    _habits.removeWhere((h) => h.id == id);
    _logs.removeWhere((_, log) => log.habitId == id);
    _pending.remove(id);
    await _save(() => _storage.deleteHabit(id));
  }

  Future<void> toggle(String habitId, DateTime date) async {
    final log = HabitLog(
      habitId: habitId,
      date: date,
      done: !isDone(habitId, date),
    );
    _logs[_logKey(habitId, date)] = log;
    await _save(() => _storage.saveLog(log));
  }

  /// Menampilkan perubahan, lalu menyimpannya. Bila penyimpanan gagal,
  /// data dimuat ulang agar layar sesuai dengan isi SQLite.
  Future<bool> _save(Future<void> Function() write) async {
    final user = _user;
    _revision++;
    _error = null;
    _notify();
    try {
      await write();
      unawaited(_sync.push());
      return true;
    } catch (_) {
      if (user != null && user == _user) {
        await _load(user);
        _error = 'Perubahan gagal disimpan. Coba lagi.';
        _notify();
      }
      return false;
    }
  }

  /// Mengirim kebiasaan yang masih antre ke API, berhenti pada kegagalan
  /// pertama. Aman dipanggil kapan saja.
  Future<void> sendPending() async {
    if (_sending || _pending.isEmpty) return;
    _sending = true;
    _notify();
    try {
      while (_pending.isNotEmpty) {
        final id = _pending.first;
        final habit = findById(id);
        if (habit != null) {
          await _api.createHabit(habit);
          await _storage.markSent(id);
        }
        _pending.remove(id);
      }
    } catch (_) {
      // Tetap di antrean; pengguna dapat mencoba lagi dari Beranda.
    } finally {
      _sending = false;
      _notify();
    }
  }

  bool isDone(String habitId, DateTime date) =>
      _logs[_logKey(habitId, date)]?.done ?? false;

  /// Jumlah hari berturut-turut. Bila hari ini belum dicentang, hitungan
  /// dimulai dari kemarin karena hari ini belum berakhir.
  int streak(String habitId) {
    var day = isDone(habitId, today) ? today : addDays(today, -1);
    var count = 0;
    while (isDone(habitId, day)) {
      count++;
      day = addDays(day, -1);
    }
    return count;
  }

  /// Jumlah centang pada minggu berjalan (Senin sampai Minggu).
  int doneThisWeek(String habitId) {
    final monday = startOfWeek(today);
    return [for (var i = 0; i < 7; i++) addDays(monday, i)]
        .where((day) => isDone(habitId, day))
        .length;
  }

  int doneCountOn(DateTime date) =>
      _habits.where((h) => isDone(h.id, date)).length;

  String _logKey(String habitId, DateTime date) => '$habitId|${dateKey(date)}';

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sync.stop();
    super.dispose();
  }
}
