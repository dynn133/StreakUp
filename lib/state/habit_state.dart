import 'package:flutter/foundation.dart';

import '../models/daily_check.dart';
import '../models/habit.dart';
import '../storage/database_helper.dart';
import '../utils/habit_stats.dart';

/// Menyimpan daftar kebiasaan dan catatan centang hariannya.
///
/// Data tetap ada setelah aplikasi ditutup karena disimpan ke SQLite. Salinannya
/// di memori dipakai agar tampilan cepat.
class HabitState extends ChangeNotifier {
  /// Jam bisa diganti saat pengujian lewat parameter clock agar
  /// tanggalnya pasti.
  HabitState(this._db, {this._clock = DateTime.now});

  final DatabaseHelper _db;
  final DateTime Function() _clock;
  final List<Habit> _habits = [];

  /// Tanggal yang sudah dicentang, dikelompokkan menurut id kebiasaan.
  final Map<String, Set<DateTime>> _doneDays = {};

  // ---------- Membaca data ----------

  DateTime get today => dateOnly(_clock());

  /// Daftar hanya bisa dibaca dari luar, tidak bisa diubah langsung.
  List<Habit> get habits => List.unmodifiable(_habits);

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

  // ---------- Mengubah data ----------
  // Database ditulis lebih dulu. Bila gagal, tampilan tidak ikut berubah.

  /// Membaca data tersimpan. Dipanggil sekali di main.dart sebelum aplikasi
  /// tampil, jadi tidak perlu notifyListeners().
  Future<void> load() async {
    final habits = await _db.getHabits();
    final checks = await _db.getChecks();

    _habits
      ..clear()
      ..addAll(habits);
    _doneDays.clear();
    for (final check in checks) {
      if (check.done) _daysOf(check.habitId).add(check.date);
    }
  }

  Future<void> add(Habit habit) async {
    await _db.insertHabit(habit);
    _habits.add(habit);
    notifyListeners();
  }

  Future<void> update(Habit habit) async {
    await _db.updateHabit(habit);
    final index = _habits.indexWhere((item) => item.id == habit.id);
    if (index == -1) return;
    _habits[index] = habit;
    notifyListeners();
  }

  /// Menghapus kebiasaan beserta semua catatan centangnya.
  Future<void> delete(String id) async {
    await _db.deleteHabit(id);
    _habits.removeWhere((habit) => habit.id == id);
    _doneDays.remove(id);
    notifyListeners();
  }

  /// Mencentang atau membatalkan centang. Hari yang belum tiba ditolak.
  Future<void> toggle(String id, DateTime day) async {
    final date = dateOnly(day);
    if (date.isAfter(today) || findById(id) == null) return;

    final done = !isDone(id, date);
    await _db.saveCheck(DailyCheck(habitId: id, date: date, done: done));
    if (done) {
      _daysOf(id).add(date);
    } else {
      _daysOf(id).remove(date);
    }
    notifyListeners();
  }

  Set<DateTime> _daysOf(String id) => _doneDays.putIfAbsent(id, () => {});
}
