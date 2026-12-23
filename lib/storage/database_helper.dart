import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/daily_check.dart';
import '../models/habit.dart';

/// Satu-satunya tempat yang berhubungan langsung dengan SQLite.
///
/// Setiap baris yang berubah diberi synced = 0, artinya belum dikirim ke
/// server. SyncService mengirimnya lalu mengubah tandanya menjadi 1.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  Future<Database>? _opening;

  /// Database dibuka satu kali saja, lalu dipakai bersama.
  Future<Database> get _database => _opening ??= _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'habits.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: _createTables,
      onUpgrade: _upgradeTables,
    );
  }

  /// Versi 2 menambah pemilik data. Data lama tidak hilang: pemiliknya kosong
  /// sampai ada akun yang masuk (lihat claimHabits).
  Future<void> _upgradeTables(Database db, int oldVersion, int _) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE habits ADD COLUMN user_id TEXT NOT NULL DEFAULT ''",
      );
    }
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE habits(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        target_per_week INTEGER NOT NULL,
        reminder_minutes INTEGER,
        user_id TEXT NOT NULL DEFAULT '',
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

  Future<void> insertHabit(String userId, Habit habit) async {
    final db = await _database;
    await db.insert('habits', {...habit.toMap(), 'user_id': userId});
  }

  Future<List<Habit>> getHabits(String userId) async {
    final db = await _database;
    final rows = await db.query(
      'habits',
      where: 'user_id = ? AND deleted = ?',
      whereArgs: [userId, 0],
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
  /// Barisnya disisakan sampai server juga selesai menghapusnya.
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

  /// Memberikan data yang dibuat sebelum ada login kepada [userId].
  Future<void> claimHabits(String userId) async {
    final db = await _database;
    await db.update(
      'habits',
      {'user_id': userId},
      where: 'user_id = ?',
      whereArgs: [''],
    );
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

  Future<List<DailyCheck>> getChecks(String userId) async {
    final db = await _database;
    final rows = await db.rawQuery(
      'SELECT c.* FROM habit_checks c JOIN habits h ON h.id = c.habit_id '
      'WHERE h.user_id = ? AND h.deleted = 0',
      [userId],
    );
    return rows.map(DailyCheck.fromMap).toList();
  }

  // ---------- Sinkronisasi: data yang belum terkirim ----------

  Future<List<Habit>> pendingHabits(String userId) async {
    final db = await _database;
    final rows = await db.query(
      'habits',
      where: 'user_id = ? AND synced = ? AND deleted = ?',
      whereArgs: [userId, 0, 0],
    );
    return rows.map(Habit.fromMap).toList();
  }

  Future<List<DailyCheck>> pendingChecks(String userId) async {
    final db = await _database;
    final rows = await db.rawQuery(
      'SELECT c.* FROM habit_checks c JOIN habits h ON h.id = c.habit_id '
      'WHERE h.user_id = ? AND h.deleted = 0 AND c.synced = 0',
      [userId],
    );
    return rows.map(DailyCheck.fromMap).toList();
  }

  /// Id kebiasaan yang sudah dihapus di HP tetapi belum di server.
  Future<List<String>> pendingDeletes(String userId) async {
    final db = await _database;
    final rows = await db.query(
      'habits',
      columns: ['id'],
      where: 'user_id = ? AND deleted = ?',
      whereArgs: [userId, 1],
    );
    return [for (final row in rows) row['id'] as String];
  }

  // ---------- Sinkronisasi: setelah berhasil terkirim ----------

  /// Tidak ditandai bila isinya sudah diubah lagi selama pengiriman.
  Future<void> markHabitSynced(Habit sent) async {
    final db = await _database;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'habits',
        where: 'id = ?',
        whereArgs: [sent.id],
      );
      if (rows.isEmpty) return;
      if (!mapEquals(Habit.fromMap(rows.first).toMap(), sent.toMap())) return;
      await txn.update(
        'habits',
        {'synced': 1},
        where: 'id = ? AND deleted = ?',
        whereArgs: [sent.id, 0],
      );
    });
  }

  Future<void> markCheckSynced(DailyCheck sent) async {
    final db = await _database;
    final map = sent.toMap();
    await db.update(
      'habit_checks',
      {'synced': 1},
      where: 'habit_id = ? AND date = ? AND done = ?',
      whereArgs: [map['habit_id'], map['date'], map['done']],
    );
  }

  /// Membuang kebiasaan dan centangnya dari HP sepenuhnya.
  Future<void> purgeHabit(String id) async {
    final db = await _database;
    await db.transaction((txn) => _purge(txn, id));
  }

  Future<void> _purge(Transaction txn, String id) async {
    await txn.delete('habit_checks', where: 'habit_id = ?', whereArgs: [id]);
    await txn.delete('habits', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Sinkronisasi: menerima data server ----------

  /// Menyamakan kebiasaan di HP dengan isi server. Perubahan di HP yang belum
  /// terkirim tidak ditimpa.
  Future<void> mergeHabits(String userId, List<Habit> fromServer) async {
    final db = await _database;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'habits',
        columns: ['id', 'synced'],
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      final synced = {for (final row in rows) row['id']: row['synced'] == 1};

      for (final habit in fromServer) {
        final data = {...habit.toMap(), 'user_id': userId, 'synced': 1};
        if (!synced.containsKey(habit.id)) {
          await txn.insert('habits', data);
        } else if (synced[habit.id]!) {
          await txn.update(
            'habits',
            data,
            where: 'id = ?',
            whereArgs: [habit.id],
          );
        }
      }

      // Pernah terkirim tetapi tidak ada lagi: dihapus dari HP lain.
      final serverIds = {for (final habit in fromServer) habit.id};
      for (final MapEntry(key: id, value: wasSent) in synced.entries) {
        if (wasSent && !serverIds.contains(id)) await _purge(txn, '$id');
      }
    });
  }

  Future<void> mergeChecks(List<DailyCheck> fromServer) async {
    final db = await _database;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'habit_checks',
        where: 'synced = ?',
        whereArgs: [0],
      );
      final pending = {
        for (final row in rows) '${row['habit_id']} ${row['date']}',
      };
      for (final check in fromServer) {
        final data = check.toMap();
        if (pending.contains('${data['habit_id']} ${data['date']}')) continue;
        await txn.insert('habit_checks', {
          ...data,
          'synced': 1,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  /// Menutup database. Dipakai saat pengujian.
  Future<void> close() async {
    await (await _database).close();
    _opening = null;
  }
}
