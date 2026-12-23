import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/daily_check.dart';
import '../models/habit.dart';

/// Satu-satunya tempat yang berhubungan langsung dengan SQLite.
///
/// Setiap baris yang berubah diberi synced = 0, artinya belum dikirim ke
/// server. Tanda ini dipakai saat sinkronisasi Firebase dibuat (Tahap 5).
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  Future<Database>? _opening;

  /// Database dibuka satu kali saja, lalu dipakai bersama.
  Future<Database> get _database => _opening ??= _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'habits.db');
    return openDatabase(path, version: 1, onCreate: _createTables);
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE habits(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        target_per_week INTEGER NOT NULL,
        reminder_minutes INTEGER,
        deleted INTEGER NOT NULL DEFAULT 0,
        synced INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE habit_checks(
        habit_id TEXT NOT NULL,
        date TEXT NOT NULL,
        done INTEGER NOT NULL,
        synced INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (habit_id, date)
      )
    ''');
  }

  // ---------- habits ----------

  Future<void> insertHabit(Habit habit) async {
    final db = await _database;
    await db.insert('habits', habit.toMap());
  }

  Future<List<Habit>> getHabits() async {
    final db = await _database;
    final rows = await db.query(
      'habits',
      where: 'deleted = ?',
      whereArgs: [0],
      orderBy: 'rowid ASC',
    );
    return rows.map(Habit.fromMap).toList();
  }

  Future<void> updateHabit(Habit habit) async {
    final db = await _database;
    await db.update(
      'habits',
      {...habit.toMap(), 'synced': 0},
      where: 'id = ?',
      whereArgs: [habit.id],
    );
  }

  /// Menghapus centangnya, lalu menandai kebiasaannya sebagai terhapus.
  /// Barisnya disisakan agar nanti server juga tahu data ini dihapus.
  Future<void> deleteHabit(String id) async {
    final db = await _database;
    // transaction: kedua langkah berhasil semua atau batal semua.
    await db.transaction((txn) async {
      await txn.delete('habit_checks', where: 'habit_id = ?', whereArgs: [id]);
      await txn.update(
        'habits',
        {'deleted': 1, 'synced': 0},
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  // ---------- habit_checks ----------

  /// Menambah catatan, atau menimpa catatan pada tanggal yang sama.
  Future<void> saveCheck(DailyCheck check) async {
    final db = await _database;
    await db.insert(
      'habit_checks',
      check.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<DailyCheck>> getChecks() async {
    final db = await _database;
    final rows = await db.query('habit_checks');
    return rows.map(DailyCheck.fromMap).toList();
  }

  /// Menutup database. Dipakai saat pengujian.
  Future<void> close() async {
    await (await _database).close();
    _opening = null;
  }
}
