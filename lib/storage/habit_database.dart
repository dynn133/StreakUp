import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/habit.dart';
import '../models/habit_log.dart';
import '../utils/date_helper.dart';
import 'habit_storage.dart';

/// Penyimpanan SQLite dengan tabel habits dan habit_logs.
/// Semua nilai dikirim lewat parameter (whereArgs), bukan digabung ke SQL.
///
/// Kolom penanda: sent (terkirim ke API simulasi), dirty (belum diterima
/// Firestore), dan deleted (dihapus, menunggu diterima Firestore).
class HabitDatabase implements HabitStorage {
  /// [path] dapat diganti pada test, misalnya menjadi database di memori.
  HabitDatabase({this.path});

  final String? path;
  Future<Database>? _opening;

  Future<Database> get _db => _opening ??= _open();

  Future<Database> _open() async {
    try {
      return await openDatabase(
        path ?? p.join(await getDatabasesPath(), 'kebiasaanku.db'),
        version: 2,
        onCreate: _create,
        onUpgrade: _upgrade,
      );
    } catch (_) {
      _opening = null; // Agar pemanggilan berikutnya mencoba lagi.
      rethrow;
    }
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE habits (
        id TEXT PRIMARY KEY,
        user TEXT NOT NULL,
        name TEXT NOT NULL,
        target_per_week INTEGER NOT NULL,
        reminder_minutes INTEGER,
        sent INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE habit_logs (
        habit_id TEXT NOT NULL,
        date TEXT NOT NULL,
        done INTEGER NOT NULL,
        PRIMARY KEY (habit_id, date)
      )
    ''');
    await _upgrade(db, 1, version);
  }

  /// Versi 2 menambahkan penanda sinkronisasi Firestore.
  Future<void> _upgrade(Database db, int from, int to) async {
    if (from >= 2) return;
    await db.execute(
      'ALTER TABLE habits ADD COLUMN dirty INTEGER NOT NULL DEFAULT 1',
    );
    await db.execute(
      'ALTER TABLE habits ADD COLUMN deleted INTEGER NOT NULL DEFAULT 0',
    );
    await db.execute(
      'ALTER TABLE habit_logs ADD COLUMN dirty INTEGER NOT NULL DEFAULT 1',
    );
  }

  Future<void> close() async {
    final opening = _opening;
    _opening = null;
    if (opening != null) await (await opening).close();
  }

  @override
  Future<HabitData> load(String user) async {
    final db = await _db;
    final habitRows = await db.query(
      'habits',
      where: 'user = ? AND deleted = 0',
      whereArgs: [user],
      orderBy: 'id',
    );
    final logRows = await db.rawQuery(
      'SELECT l.* FROM habit_logs l JOIN habits h ON h.id = l.habit_id '
      'WHERE h.user = ? AND h.deleted = 0',
      [user],
    );
    return HabitData(
      habits: habitRows.map(_toHabit).toList(),
      logs: logRows.map(_toLog).toList(),
      unsentIds: {
        for (final row in habitRows)
          if (row['sent'] == 0) row['id'] as String,
      },
    );
  }

  @override
  Future<void> insertHabit(String user, Habit habit) async {
    final db = await _db;
    await db.insert('habits', {
      'id': habit.id,
      'user': user,
      ..._fromHabit(habit),
    });
  }

  @override
  Future<void> updateHabit(Habit habit) async {
    final db = await _db;
    await db.update(
      'habits',
      {..._fromHabit(habit), 'dirty': 1},
      where: 'id = ?',
      whereArgs: [habit.id],
    );
  }

  @override
  Future<void> saveLog(HabitLog log) async {
    final db = await _db;
    await db.insert('habit_logs', {
      ..._fromLog(log),
      'dirty': 1,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> deleteHabit(String id) async {
    final db = await _db;
    await db.update(
      'habits',
      {'deleted': 1, 'dirty': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> markSent(String id) async {
    final db = await _db;
    await db.update('habits', {'sent': 1}, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<PendingChanges> pendingChanges(String user) async {
    final db = await _db;
    final habitRows = await db.query(
      'habits',
      where: 'user = ? AND dirty = 1',
      whereArgs: [user],
    );
    final logRows = await db.rawQuery(
      'SELECT l.* FROM habit_logs l JOIN habits h ON h.id = l.habit_id '
      'WHERE h.user = ? AND h.deleted = 0 AND l.dirty = 1',
      [user],
    );
    final deleted = <String, List<HabitLog>>{};
    for (final row in habitRows.where((row) => row['deleted'] == 1)) {
      final id = row['id'] as String;
      final logs = await db.query(
        'habit_logs',
        where: 'habit_id = ?',
        whereArgs: [id],
      );
      deleted[id] = logs.map(_toLog).toList();
    }
    return PendingChanges(
      habits: [
        for (final row in habitRows)
          if (row['deleted'] == 0) _toHabit(row),
      ],
      logs: logRows.map(_toLog).toList(),
      deleted: deleted,
    );
  }

  @override
  Future<void> markHabitSynced(Habit habit) async {
    final db = await _db;
    await db.update(
      'habits',
      {'dirty': 0},
      // COALESCE dipakai karena NULL tidak pernah sama dengan NULL di SQL.
      where:
          'id = ? AND deleted = 0 AND name = ? AND target_per_week = ? '
          'AND COALESCE(reminder_minutes, -1) = ?',
      whereArgs: [
        habit.id,
        habit.name,
        habit.targetPerWeek,
        habit.reminderMinutes ?? -1,
      ],
    );
  }

  @override
  Future<void> markLogSynced(HabitLog log) async {
    final db = await _db;
    await db.update(
      'habit_logs',
      {'dirty': 0},
      where: 'habit_id = ? AND date = ? AND done = ?',
      whereArgs: [log.habitId, dateKey(log.date), log.done ? 1 : 0],
    );
  }

  @override
  Future<void> purgeHabit(String id) async {
    final db = await _db;
    await db.transaction((txn) => _purge(txn, id));
  }

  Future<void> _purge(Transaction txn, String id) async {
    await txn.delete('habit_logs', where: 'habit_id = ?', whereArgs: [id]);
    await txn.delete('habits', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> mergeHabits(String user, List<Habit> remote) async {
    final db = await _db;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'habits',
        columns: ['id', 'dirty'],
        where: 'user = ?',
        whereArgs: [user],
      );
      final dirtyById = {
        for (final row in rows) row['id'] as String: row['dirty'] == 1,
      };
      for (final habit in remote) {
        final dirty = dirtyById.remove(habit.id);
        if (dirty == true) continue;
        // Kebiasaan dari server sudah pernah dikirim oleh perangkat lain.
        await txn.insert('habits', {
          'id': habit.id,
          'user': user,
          ..._fromHabit(habit),
          'sent': 1,
          'dirty': 0,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        await txn.update(
          'habits',
          _fromHabit(habit),
          where: 'id = ?',
          whereArgs: [habit.id],
        );
      }
      // Sisanya tidak ada di server. Yang bersih berarti dihapus dari
      // perangkat lain; yang kotor berarti belum sempat dikirim.
      for (final entry in dirtyById.entries) {
        if (!entry.value) await _purge(txn, entry.key);
      }
    });
  }

  @override
  Future<void> mergeLogs(List<HabitLog> remote) async {
    final db = await _db;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final log in remote) {
        final row = _fromLog(log);
        batch.insert('habit_logs', {
          ...row,
          'dirty': 0,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        batch.update(
          'habit_logs',
          {'done': row['done']},
          where: 'habit_id = ? AND date = ? AND dirty = 0',
          whereArgs: [row['habit_id'], row['date']],
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Habit _toHabit(Map<String, Object?> row) => Habit(
    id: row['id'] as String,
    name: row['name'] as String,
    targetPerWeek: row['target_per_week'] as int,
    reminderMinutes: row['reminder_minutes'] as int?,
  );

  Map<String, Object?> _fromHabit(Habit habit) => {
    'name': habit.name,
    'target_per_week': habit.targetPerWeek,
    'reminder_minutes': habit.reminderMinutes,
  };

  HabitLog _toLog(Map<String, Object?> row) => HabitLog(
    habitId: row['habit_id'] as String,
    date: DateTime.parse(row['date'] as String),
    done: row['done'] == 1,
  );

  Map<String, Object?> _fromLog(HabitLog log) => {
    'habit_id': log.habitId,
    'date': dateKey(log.date),
    'done': log.done ? 1 : 0,
  };
}
