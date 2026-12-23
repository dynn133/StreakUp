import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/models/habit_log.dart';
import 'package:kebiasaanku/storage/habit_storage.dart';
import 'package:kebiasaanku/utils/date_helper.dart';

/// Penyimpanan di memori. Isi [fail] dengan true untuk meniru kegagalan tulis.
class FakeHabitStorage implements HabitStorage {
  final Map<String, (String, Habit)> _habits = {};
  final Map<String, HabitLog> _logs = {};
  final Set<String> _sent = {};
  bool fail = false;

  void _check() {
    if (fail) throw Exception('gagal menulis');
  }

  @override
  Future<HabitData> load(String user) async {
    final habits = [
      for (final (owner, habit) in _habits.values)
        if (owner == user) habit,
    ];
    final ids = {for (final habit in habits) habit.id};
    return HabitData(
      habits: habits,
      logs: _logs.values.where((l) => ids.contains(l.habitId)).toList(),
      unsentIds: ids.difference(_sent),
    );
  }

  @override
  Future<void> insertHabit(String user, Habit habit) async {
    _check();
    _habits[habit.id] = (user, habit);
  }

  @override
  Future<void> updateHabit(Habit habit) async {
    _check();
    _habits[habit.id] = (_habits[habit.id]!.$1, habit);
  }

  @override
  Future<void> deleteHabit(String id) async {
    _check();
    _habits.remove(id);
    _logs.removeWhere((_, log) => log.habitId == id);
  }

  @override
  Future<void> saveLog(HabitLog log) async {
    _check();
    _logs['${log.habitId}|${dateKey(log.date)}'] = log;
  }

  @override
  Future<void> markSent(String id) async => _sent.add(id);

  // Sinkronisasi diuji terpisah dengan SQLite asli di habit_sync_test.dart.
  @override
  Future<PendingChanges> pendingChanges(String user) async =>
      const PendingChanges();

  @override
  Future<void> markHabitSynced(Habit habit) async {}

  @override
  Future<void> markLogSynced(HabitLog log) async {}

  @override
  Future<void> purgeHabit(String id) async {}

  @override
  Future<void> mergeHabits(String user, List<Habit> remote) async {}

  @override
  Future<void> mergeLogs(List<HabitLog> remote) async {}
}
