import '../models/habit.dart';
import '../models/habit_log.dart';

/// Seluruh data kebiasaan milik satu pengguna.
class HabitData {
  const HabitData({
    this.habits = const [],
    this.logs = const [],
    this.unsentIds = const {},
  });

  final List<Habit> habits;
  final List<HabitLog> logs;

  /// Id kebiasaan yang belum berhasil dikirim ke API simulasi.
  final Set<String> unsentIds;
}

/// Perubahan lokal yang belum diterima Firestore.
class PendingChanges {
  const PendingChanges({
    this.habits = const [],
    this.logs = const [],
    this.deleted = const {},
  });

  final List<Habit> habits;
  final List<HabitLog> logs;

  /// Id kebiasaan yang dihapus beserta riwayat centangnya.
  final Map<String, List<HabitLog>> deleted;

  bool get isEmpty => habits.isEmpty && logs.isEmpty && deleted.isEmpty;
}

/// Kontrak penyimpanan lokal, agar state dapat diuji tanpa database asli.
///
/// Setiap perubahan dari pengguna ditandai "kotor" sampai server menerimanya.
abstract class HabitStorage {
  Future<HabitData> load(String user);
  Future<void> insertHabit(String user, Habit habit);
  Future<void> updateHabit(Habit habit);
  Future<void> saveLog(HabitLog log);

  /// Menyembunyikan kebiasaan; baris aslinya dibuang oleh [purgeHabit]
  /// setelah penghapusan diterima server.
  Future<void> deleteHabit(String id);

  /// Menandai kebiasaan sudah terkirim ke API simulasi.
  Future<void> markSent(String id);

  Future<PendingChanges> pendingChanges(String user);

  /// Menghapus tanda kotor, kecuali datanya sudah berubah lagi sejak dikirim.
  Future<void> markHabitSynced(Habit habit);
  Future<void> markLogSynced(HabitLog log);
  Future<void> purgeHabit(String id);

  /// Menyamakan data lokal dengan isi server. Baris yang masih kotor tidak
  /// disentuh karena perubahan lokal belum sempat dikirim.
  Future<void> mergeHabits(String user, List<Habit> remote);
  Future<void> mergeLogs(List<HabitLog> remote);
}
