import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/models/habit_log.dart';
import 'package:kebiasaanku/storage/habit_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfiNoIsolate;

  late HabitDatabase db;
  const habit = Habit(
    id: 'a',
    name: "Baca 'buku'",
    targetPerWeek: 5,
    reminderMinutes: 390,
  );

  setUp(() async {
    db = HabitDatabase(path: inMemoryDatabasePath);
    await db.insertHabit('u1', habit);
  });

  // Menutup database agar test berikutnya mulai dari keadaan kosong.
  tearDown(() => db.close());

  test('menyimpan, mengubah, dan memisahkan data per pengguna', () async {
    expect((await db.load('u1')).habits.single.toJson(), habit.toJson());
    expect((await db.load('u2')).habits, isEmpty);

    await db.updateHabit(const Habit(id: 'a', name: 'Lari', targetPerWeek: 2));
    final updated = (await db.load('u1')).habits.single;
    expect(updated.name, 'Lari');
    expect(updated.reminderMinutes, isNull);
  });

  test('centang pada tanggal yang sama ditimpa, bukan digandakan', () async {
    final date = DateTime(2026, 12, 23);
    await db.saveLog(HabitLog(habitId: 'a', date: date, done: true));
    await db.saveLog(HabitLog(habitId: 'a', date: date, done: false));
    final log = (await db.load('u1')).logs.single;
    expect(log.done, isFalse);
    expect(log.date, date);
  });

  test('status kirim bertahan setelah kebiasaan diubah', () async {
    expect((await db.load('u1')).unsentIds, {'a'});
    await db.markSent('a');
    await db.updateHabit(habit);
    expect((await db.load('u1')).unsentIds, isEmpty);
  });

  test(
    'penghapusan disembunyikan dulu, lalu dibuang bersama centangnya',
    () async {
      final log = HabitLog(habitId: 'a', date: DateTime(2026), done: true);
      await db.saveLog(log);
      await db.deleteHabit('a');
      expect((await db.load('u1')).habits, isEmpty);
      expect((await db.pendingChanges('u1')).deleted['a'], hasLength(1));

      await db.purgeHabit('a');
      // Dimasukkan lagi dengan id sama: centang lama tidak boleh muncul.
      await db.insertHabit('u1', habit);
      expect((await db.load('u1')).logs, isEmpty);
    },
  );

  test('database versi 1 dinaikkan tanpa kehilangan data', () async {
    final dir = await Directory.systemTemp.createTemp('kebiasaanku');
    final path = '${dir.path}/lama.db';
    final old = await openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE habits (id TEXT PRIMARY KEY, user TEXT NOT NULL, '
          'name TEXT NOT NULL, target_per_week INTEGER NOT NULL, '
          'reminder_minutes INTEGER, sent INTEGER NOT NULL DEFAULT 0)',
        );
        await db.execute(
          'CREATE TABLE habit_logs (habit_id TEXT NOT NULL, '
          'date TEXT NOT NULL, done INTEGER NOT NULL, '
          'PRIMARY KEY (habit_id, date))',
        );
        await db.insert('habits', {
          'id': 'x',
          'user': 'u1',
          'name': 'Lama',
          'target_per_week': 1,
        });
      },
    );
    await old.close();

    final upgraded = HabitDatabase(path: path);
    expect((await upgraded.load('u1')).habits.single.name, 'Lama');
    expect((await upgraded.pendingChanges('u1')).habits, hasLength(1));
    await upgraded.close();
    await dir.delete(recursive: true);
  });
}
