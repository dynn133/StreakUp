import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/daily_check.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/state/habit_state.dart';
import 'package:kebiasaanku/storage/database_helper.dart';
import 'package:path/path.dart' show join;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/test_app.dart';

/// Memakai SQLite sungguhan yang berjalan di komputer.
void main() {
  final db = DatabaseHelper.instance;
  final today = DateTime(2026, 12, 24);
  late Directory folder;

  setUp(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    folder = await Directory.systemTemp.createTemp('kebiasaanku_test');
    await databaseFactory.setDatabasesPath(folder.path);
  });

  tearDown(() async {
    await db.close();
    await folder.delete(recursive: true);
  });

  /// Meniru aplikasi yang ditutup lalu dibuka lagi.
  Future<HabitState> reopen() async {
    await db.close();
    return openHabits(db);
  }

  test('semua isi kebiasaan tersimpan, termasuk jam pengingat', () async {
    await db.insertHabit(
      'u1',
      const Habit(
        id: '1',
        name: "Jum'at bersih",
        category: HabitCategory.lainnya,
        targetPerWeek: 1,
        reminder: TimeOfDay(hour: 5, minute: 30),
      ),
    );
    await db.insertHabit('u1', belajar);

    final state = await reopen();
    final habit = state.habits.first;
    expect(habit.name, "Jum'at bersih");
    expect(habit.category, HabitCategory.lainnya);
    expect(habit.targetPerWeek, 1);
    expect(habit.reminder, const TimeOfDay(hour: 5, minute: 30));
    expect(state.habits.last.reminder, isNull);
  });

  test('centang dan streak tetap ada setelah dibuka ulang', () async {
    var state = await reopen();
    await state.add(belajar);
    await state.toggle('belajar', today);
    await state.toggle('belajar', DateTime(2026, 12, 23));

    state = await reopen();
    expect(state.isDone('belajar', today), isTrue);
    expect(state.streakOf('belajar'), 2);

    // Membatalkan centang juga harus tersimpan.
    await state.toggle('belajar', today);
    state = await reopen();
    expect(state.isDone('belajar', today), isFalse);
    expect(state.streakOf('belajar'), 1);
  });

  test('update hanya mengubah kebiasaan yang dipilih', () async {
    await db.insertHabit('u1', belajar);
    await db.insertHabit('u1', olahraga);
    await db.updateHabit(
      const Habit(
        id: 'olahraga',
        name: 'Lari pagi',
        category: HabitCategory.olahraga,
        targetPerWeek: 5,
      ),
    );
    final names = (await db.getHabits('u1')).map((habit) => habit.name);
    expect(names, ['Belajar 30 menit', 'Lari pagi']);
  });

  test('delete menghapus kebiasaan dan centangnya saja', () async {
    await db.insertHabit('u1', belajar);
    await db.insertHabit('u1', olahraga);
    for (final id in ['belajar', 'olahraga']) {
      await db.saveCheck(DailyCheck(habitId: id, date: today, done: true));
    }
    await db.deleteHabit('belajar');

    final state = await reopen();
    expect(state.habits.single.id, 'olahraga');
    expect((await db.getChecks('u1')).single.habitId, 'olahraga');
  });

  test('data pengguna lain tidak ikut terbaca', () async {
    await db.insertHabit('u1', belajar);
    await db.insertHabit('u2', olahraga);
    await db.saveCheck(
      DailyCheck(habitId: 'olahraga', date: today, done: true),
    );
    expect((await db.getHabits('u1')).single.id, 'belajar');
    expect(await db.getChecks('u1'), isEmpty);
  });

  test('data versi 1 tetap ada dan menjadi milik akun pertama', () async {
    // Membuat database seperti pada Tahap 3, sebelum ada kolom user_id.
    final old = await openDatabase(
      join(folder.path, 'habits.db'),
      version: 1,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE habits(id TEXT PRIMARY KEY, name TEXT NOT NULL, '
          'category TEXT NOT NULL, target_per_week INTEGER NOT NULL, '
          'reminder_minutes INTEGER, deleted INTEGER NOT NULL DEFAULT 0, '
          'synced INTEGER NOT NULL DEFAULT 0)',
        );
        await db.execute(
          'CREATE TABLE habit_checks(habit_id TEXT NOT NULL, '
          'date TEXT NOT NULL, done INTEGER NOT NULL, '
          'synced INTEGER NOT NULL DEFAULT 0, PRIMARY KEY (habit_id, date))',
        );
      },
    );
    await old.insert('habits', belajar.toMap());
    await old.insert(
      'habit_checks',
      DailyCheck(habitId: 'belajar', date: today, done: true).toMap(),
    );
    await old.close();

    final state = await openHabits(db);
    expect(state.habits.single.name, 'Belajar 30 menit');
    expect(state.isDone('belajar', today), isTrue);
    await db.claimHabits('u2');
    expect(await db.getHabits('u2'), isEmpty);
  });
}
