import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/models/habit_log.dart';
import 'package:kebiasaanku/services/habit_sync.dart';
import 'package:kebiasaanku/storage/habit_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/fake_habit_cloud.dart';

const _habit = Habit(id: 'a', name: 'Belajar', targetPerWeek: 5);
final _log = HabitLog(habitId: 'a', date: DateTime(2026, 12, 23), done: true);

/// Satu perangkat: SQLite dan sinkronisasinya sendiri.
class _Device {
  _Device(FakeHabitCloud cloud) {
    // Berkas terpisah: database di memori ternyata dipakai bersama.
    final dir = Directory.systemTemp.createTempSync('kebiasaanku');
    db = HabitDatabase(path: '${dir.path}/uji.db');
    sync = HabitSync(db, cloud, timeout: const Duration(milliseconds: 50));
    sync.start('u', () async => merges++);
    addTearDown(() async {
      sync.stop();
      await settle();
      await db.close();
      dir.deleteSync(recursive: true);
    });
  }

  late final HabitDatabase db;
  late final HabitSync sync;
  int merges = 0;

  Future<List<String>> names() async => [
    for (final h in (await db.load('u')).habits) h.name,
  ];
}

Future<void> settle() => Future.delayed(const Duration(milliseconds: 200));

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfiNoIsolate;

  late FakeHabitCloud cloud;
  setUp(() => cloud = FakeHabitCloud());

  test('perubahan satu perangkat sampai ke perangkat lain', () async {
    final a = _Device(cloud);
    final b = _Device(cloud);
    await a.db.insertHabit('u', _habit);
    await a.db.saveLog(_log);
    await a.sync.push();
    await settle();

    expect(await b.names(), ['Belajar']);
    expect((await b.db.load('u')).logs.single.done, isTrue);
    // Data dari server tidak dikirim ulang ke API simulasi.
    expect((await b.db.load('u')).unsentIds, isEmpty);
    expect((await a.db.pendingChanges('u')).isEmpty, isTrue);
  });

  test('perubahan offline terkirim sendiri saat koneksi kembali', () async {
    cloud.online = false;
    final a = _Device(cloud);
    await a.db.insertHabit('u', _habit);
    await a.sync.push();
    expect(cloud.habits, isEmpty);
    expect((await a.db.pendingChanges('u')).habits, hasLength(1));

    cloud.online = true;
    await settle();
    expect(cloud.habits.keys, ['a']);
    expect(await a.names(), ['Belajar']);
    expect((await a.db.pendingChanges('u')).isEmpty, isTrue);
  });

  test('perubahan lokal yang tertunda tidak ditimpa data server', () async {
    cloud.habits['a'] = _habit;
    final a = _Device(cloud);
    await settle();
    cloud.online = false;
    await a.db.updateHabit(
      const Habit(id: 'a', name: 'Membaca', targetPerWeek: 3),
    );
    cloud.online = true;
    await settle();
    expect(await a.names(), ['Membaca']);
    expect(cloud.habits['a']!.name, 'Membaca');
  });

  test('penghapusan offline menyebar dan tidak muncul lagi', () async {
    cloud.habits['a'] = _habit;
    cloud.logs['a_2026-12-23'] = _log;
    final a = _Device(cloud);
    final b = _Device(cloud);
    await settle();
    expect(await b.names(), ['Belajar']);

    cloud.online = false;
    await a.db.deleteHabit('a');
    expect(await a.names(), isEmpty);
    cloud.online = true;
    await settle();
    expect(cloud.habits, isEmpty);
    expect(cloud.logs, isEmpty);
    expect(await a.names(), isEmpty);
    expect(await b.names(), isEmpty);
  });

  test('tanda kotor bertahan bila data berubah saat sedang dikirim', () async {
    final db = HabitDatabase(path: inMemoryDatabasePath);
    addTearDown(db.close);
    await db.insertHabit('u', _habit);
    await db.updateHabit(
      const Habit(id: 'a', name: 'Membaca', targetPerWeek: 5),
    );
    await db.markHabitSynced(_habit); // Konfirmasi untuk versi lama.
    expect((await db.pendingChanges('u')).habits.single.name, 'Membaca');
  });
}
