import 'package:kebiasaanku/models/daily_check.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/storage/database_helper.dart';

/// Pengganti database untuk test tampilan, supaya cepat dan tanpa file.
/// Database aslinya diuji di database_helper_test.dart.
class FakeDatabase implements DatabaseHelper {
  FakeDatabase(this.habits);

  final List<Habit> habits;

  /// Bila true, semua perintah menulis gagal.
  bool failWrites = false;

  Future<void> _write() async {
    if (failWrites) throw Exception('Database gagal menulis');
  }

  @override
  Future<List<Habit>> getHabits() async => habits;

  @override
  Future<List<DailyCheck>> getChecks() async => [];

  @override
  Future<void> insertHabit(Habit habit) => _write();

  @override
  Future<void> updateHabit(Habit habit) => _write();

  @override
  Future<void> deleteHabit(String id) => _write();

  @override
  Future<void> saveCheck(DailyCheck check) => _write();

  @override
  Future<void> close() async {}
}
