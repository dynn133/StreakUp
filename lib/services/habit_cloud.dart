import '../models/habit.dart';
import '../models/habit_log.dart';

/// Kontrak penyimpanan cloud. [uid] adalah pemilik data.
abstract class HabitCloud {
  /// Memancarkan seluruh isi yang sudah dikonfirmasi server, secara realtime.
  /// Tidak memancarkan apa pun selama offline.
  Stream<List<Habit>> watchHabits(String uid);
  Stream<List<HabitLog>> watchLogs(String uid);

  /// Ketiganya baru selesai setelah server menerima perubahan.
  Future<void> saveHabit(String uid, Habit habit);
  Future<void> saveLog(String uid, HabitLog log);
  Future<void> deleteHabit(String uid, String id, List<HabitLog> logs);
}
