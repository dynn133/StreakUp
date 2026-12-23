import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/daily_check.dart';
import '../models/habit.dart';
import '../models/reminder.dart';
import '../services/sync_service.dart';
import '../storage/database_helper.dart';
import '../utils/habit_stats.dart';

/// Menyimpan daftar kebiasaan dan catatan centang hariannya.
///
/// Data tetap ada setelah aplikasi ditutup karena disimpan ke SQLite. Salinannya
/// di memori dipakai agar tampilan cepat.
class HabitState extends ChangeNotifier {
  /// Jam bisa diganti saat pengujian lewat parameter clock agar
  /// tanggalnya pasti.
  HabitState(this._db, this._sync, {this._clock = DateTime.now});

  final DatabaseHelper _db;
  final SyncService _sync;
  final DateTime Function() _clock;
  String? _userId;
  int _pendingCount = 0;
  final List<Habit> _habits = [];

  /// Tanggal yang sudah dicentang, dikelompokkan menurut id kebiasaan.
  final Map<String, Set<DateTime>> _doneDays = {};

  // ---------- Membaca data ----------

  DateTime get today => dateOnly(_clock());

  /// Daftar hanya bisa dibaca dari luar, tidak bisa diubah langsung.
  List<Habit> get habits => List.unmodifiable(_habits);

  /// Jumlah perubahan yang belum terkirim ke server.
  int get pendingCount => _pendingCount;

  /// Mengembalikan null bila kebiasaan sudah dihapus.
  Habit? findById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  bool isDone(String id, DateTime day) =>
      _doneDays[id]?.contains(dateOnly(day)) ?? false;

  /// Jumlah kebiasaan yang dicentang pada satu hari.
  int doneOn(DateTime day) =>
      _habits.where((habit) => isDone(habit.id, day)).length;

  /// Jumlah hari satu kebiasaan dicentang dalam minggu ini.
  int doneThisWeek(String id) =>
      weekOf(today).where((day) => isDone(id, day)).length;

  int streakOf(String id) => countStreak(_doneDays[id] ?? {}, today);

  /// Pengingat berikutnya untuk setiap kebiasaan yang memakai jam pengingat.
  List<Reminder> get reminders => [
    for (final habit in _habits)
      if (habit.reminder case final time?)
        Reminder(
          title: habit.name,
          time: nextReminder(
            time,
            now: _clock(),
            doneToday: isDone(habit.id, today),
          ),
        ),
  ];

  // ---------- Pengguna ----------

  /// Menampilkan data milik [userId] dan memulai sinkronisasi.
  Future<void> openUser(String userId) async {
    _userId = userId;
    await _db.claimHabits(userId);
    await _reload();
    _sync.start(userId, onChanged: _reload);
  }

  /// Mengosongkan tampilan saat keluar. Datanya tetap ada di SQLite.
  void closeUser() {
    _userId = null;
    _sync.stop();
    _habits.clear();
    _doneDays.clear();
    _pendingCount = 0;
    notifyListeners();
  }

  // ---------- Mengubah data ----------
  // Urutannya selalu sama: tulis ke SQLite, baca ulang, lalu kirim ke server.
  // Bila SQLite gagal menulis, tampilan tidak ikut berubah.

  Future<void> add(Habit habit) async {
    await _db.insertHabit(_userId!, habit);
    await _reloadAndSend();
  }

  Future<void> update(Habit habit) async {
    await _db.updateHabit(habit);
    await _reloadAndSend();
  }

  /// Menghapus kebiasaan beserta semua catatan centangnya.
  Future<void> delete(String id) async {
    await _db.deleteHabit(id);
    await _reloadAndSend();
  }

  /// Mencentang atau membatalkan centang. Hari yang belum tiba ditolak.
  Future<void> toggle(String id, DateTime day) async {
    final date = dateOnly(day);
    if (date.isAfter(today) || findById(id) == null) return;
    await _db.saveCheck(
      DailyCheck(habitId: id, date: date, done: !isDone(id, date)),
    );
    await _reloadAndSend();
  }

  Future<void> _reloadAndSend() async {
    await _reload();
    // Tidak ditunggu, supaya aplikasi tetap cepat saat internet lambat.
    unawaited(_sync.push());
  }

  /// Membaca ulang isi SQLite lalu memperbarui tampilan.
  Future<void> _reload() async {
    final userId = _userId;
    if (userId == null) return;
    final habits = await _db.getHabits(userId);
    final checks = await _db.getChecks(userId);
    final pendingHabits = await _db.pendingHabits(userId);
    final pendingChecks = await _db.pendingChecks(userId);
    final pendingDeletes = await _db.pendingDeletes(userId);
    // Pengguna bisa saja keluar selagi data dibaca.
    if (userId != _userId) return;

    _habits
      ..clear()
      ..addAll(habits);
    _doneDays.clear();
    for (final check in checks) {
      if (!check.done) continue;
      _doneDays.putIfAbsent(check.habitId, () => {}).add(check.date);
    }
    _pendingCount =
        pendingHabits.length + pendingChecks.length + pendingDeletes.length;
    notifyListeners();
  }
}
