import 'package:kebiasaanku/models/daily_check.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/storage/database_helper.dart';

/// Pengganti database untuk test tampilan, supaya cepat dan tanpa file.
/// Database aslinya diuji di database_helper_test.dart.
class FakeDatabase implements DatabaseHelper {
  FakeDatabase(List<Habit> habits) : _habits = [...habits];

  final List<Habit> _habits;
  final List<DailyCheck> _checks = [];

  /// Bila true, semua perintah menulis gagal.
  bool failWrites = false;

  void _write(void Function() change) {
    if (failWrites) throw Exception('Database gagal menulis');
    change();
  }

  @override
  Future<List<Habit>> getHabits(String userId) async => [..._habits];

  @override
  Future<List<DailyCheck>> getChecks(String userId) async => [..._checks];

  @override
  Future<void> insertHabit(String userId, Habit habit) async =>
      _write(() => _habits.add(habit));

  @override
  Future<void> updateHabit(Habit habit) async => _write(() {
    _habits[_habits.indexWhere((item) => item.id == habit.id)] = habit;
  });

  @override
  Future<void> deleteHabit(String id) async => _write(() {
    _habits.removeWhere((habit) => habit.id == id);
    _checks.removeWhere((check) => check.habitId == id);
  });

  @override
  Future<void> saveCheck(DailyCheck check) async => _write(() {
    _checks
      ..removeWhere((c) => c.habitId == check.habitId && c.date == check.date)
      ..add(check);
  });

  // Sinkronisasi tidak dibahas di test yang memakai class ini.

  @override
  Future<void> claimHabits(String userId) async {}

  @override
  Future<List<Habit>> pendingHabits(String userId) async => [];

  @override
  Future<List<DailyCheck>> pendingChecks(String userId) async => [];

  @override
  Future<List<String>> pendingDeletes(String userId) async => [];

  @override
  Future<void> markHabitSynced(Habit sent) async {}

  @override
  Future<void> markCheckSynced(DailyCheck sent) async {}

  @override
  Future<void> purgeHabit(String id) async {}

  @override
  Future<void> mergeHabits(String userId, List<Habit> fromServer) async {}

  @override
  Future<void> mergeChecks(List<DailyCheck> fromServer) async {}

  @override
  Future<void> close() async {}
}
