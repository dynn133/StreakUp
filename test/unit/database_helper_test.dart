import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/daily_check.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/state/habit_state.dart';
import 'package:kebiasaanku/storage/database_helper.dart';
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
    final state = HabitState(db, clock: () => thursday);
    await state.load();
    return state;
  }

  test('semua isi kebiasaan tersimpan, termasuk jam pengingat', () async {
    await db.insertHabit(
      const Habit(
        id: '1',
        name: "Jum'at bersih",
        category: HabitCategory.lainnya,
        targetPerWeek: 1,
        reminder: TimeOfDay(hour: 5, minute: 30),
      ),
    );
    await db.insertHabit(belajar);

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
    await db.insertHabit(belajar);
    await db.insertHabit(olahraga);
    await db.updateHabit(
      const Habit(
        id: 'olahraga',
        name: 'Lari pagi',
        category: HabitCategory.olahraga,
        targetPerWeek: 5,
      ),
    );
    final names = (await db.getHabits()).map((habit) => habit.name);
    expect(names, ['Belajar 30 menit', 'Lari pagi']);
  });

  test('delete menghapus kebiasaan dan centangnya saja', () async {
    await db.insertHabit(belajar);
    await db.insertHabit(olahraga);
    for (final id in ['belajar', 'olahraga']) {
      await db.saveCheck(DailyCheck(habitId: id, date: today, done: true));
    }
    await db.deleteHabit('belajar');

    final state = await reopen();
    expect(state.habits.single.id, 'olahraga');
    expect((await db.getChecks()).single.habitId, 'olahraga');
  });
}
