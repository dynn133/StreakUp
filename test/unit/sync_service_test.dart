import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/daily_check.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/services/sync_service.dart';
import 'package:kebiasaanku/state/habit_state.dart';
import 'package:kebiasaanku/storage/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/fake_services.dart';
import '../helpers/test_app.dart';

/// Menguji sinkronisasi dengan SQLite sungguhan dan server tiruan.
void main() {
  final db = DatabaseHelper.instance;
  final today = DateTime(2026, 12, 24);
  late Directory folder;
  late FakeCloud cloud;
  late HabitState state;

  /// Menunggu pekerjaan di belakang layar. Bila [done] diberikan, ditunggu
  /// sampai benar (paling lama 5 detik), jadi tidak gagal di laptop yang sibuk.
  Future<void> settle([bool Function()? done]) async {
    final limit = DateTime.now().add(const Duration(seconds: 5));
    while (done != null && !done() && DateTime.now().isBefore(limit)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }

  bool synced() =>
      state.syncStatus.value == SyncStatus.synced && state.pendingCount == 0;

  setUp(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    folder = await Directory.systemTemp.createTemp('kebiasaanku_sync');
    await databaseFactory.setDatabasesPath(folder.path);
    cloud = FakeCloud();
    state = HabitState(db, SyncService(db, cloud), clock: () => thursday);
    await state.openUser('u1');
    await settle(synced);
  });

  tearDown(() async {
    state.closeUser();
    await settle();
    await db.close();
    await folder.delete(recursive: true);
  });

  test('perubahan langsung terkirim saat online', () async {
    await state.add(belajar);
    await state.toggle('belajar', today);
    await settle(synced);

    expect(cloud.habits['belajar']?.name, 'Belajar 30 menit');
    expect(cloud.checks.values.single.done, isTrue);
    expect(state.pendingCount, 0);
  });

  test('perubahan saat offline terkirim setelah online lagi', () async {
    cloud.online = false;
    await state.add(belajar);
    await state.toggle('belajar', today);
    await settle();
    expect(cloud.habits, isEmpty);
    expect(state.isDone('belajar', today), isTrue);
    expect(state.pendingCount, 2);

    cloud.online = true;
    cloud.notify();
    await settle(synced);
    expect(cloud.habits, hasLength(1));
    expect(cloud.checks, hasLength(1));
    expect(state.pendingCount, 0);
  });

  test('menghapus juga menghapus di server', () async {
    await state.add(belajar);
    await state.toggle('belajar', today);
    await settle(synced);
    await state.delete('belajar');
    await settle(() => cloud.habits.isEmpty && synced());

    expect(cloud.habits, isEmpty);
    expect(cloud.checks, isEmpty);
    expect(await db.pendingDeletes('u1'), isEmpty);
  });

  test('perubahan dari HP lain langsung tampil', () async {
    cloud.habits['olahraga'] = olahraga;
    cloud.checks['x'] = DailyCheck(
      habitId: 'olahraga',
      date: today,
      done: true,
    );
    cloud.notify();
    await settle(() => state.isDone('olahraga', today));
    expect(state.habits.single.name, 'Berolahraga');
    expect(state.isDone('olahraga', today), isTrue);

    cloud.habits.clear();
    cloud.notify();
    await settle(() => state.habits.isEmpty);
    expect(state.habits, isEmpty);
  });

  test('perubahan yang belum terkirim tidak ditimpa data server', () async {
    await state.add(belajar);
    await settle(synced);
    cloud.online = false;
    await state.update(
      const Habit(
        id: 'belajar',
        name: 'Belajar 1 jam',
        category: HabitCategory.belajar,
        targetPerWeek: 5,
      ),
    );
    await settle();
    await db.mergeHabits('u1', [belajar]);
    expect((await db.getHabits('u1')).single.name, 'Belajar 1 jam');

    // Diubah lagi selama pengiriman: tidak boleh dianggap sudah terkirim.
    await db.markHabitSynced(belajar);
    expect(await db.pendingHabits('u1'), hasLength(1));
  });

  test('keluar mengosongkan tampilan tetapi tidak menghapus data', () async {
    await state.add(belajar);
    await settle(synced);
    state.closeUser();
    expect(state.habits, isEmpty);

    await state.openUser('u2');
    expect(state.habits, isEmpty);
    expect(await db.getHabits('u1'), hasLength(1));
  });

  group('status', () {
    test('synced setelah semua data diterima dan terkirim', () async {
      expect(state.syncStatus.value, SyncStatus.synced);
      final seen = <SyncStatus>[];
      state.syncStatus.addListener(() => seen.add(state.syncStatus.value));
      await state.add(belajar);
      await settle(() => seen.length >= 2);
      expect(seen, [SyncStatus.syncing, SyncStatus.synced]);
    });

    test('offline saat koneksi putus, lalu synced lagi', () async {
      cloud.online = false;
      cloud.notify();
      await settle(() => state.syncStatus.value == SyncStatus.offline);
      expect(state.syncStatus.value, SyncStatus.offline);

      cloud.online = true;
      cloud.notify();
      await settle(synced);
      expect(state.syncStatus.value, SyncStatus.synced);
    });

    test('failed bila server menolak, lalu synced setelah Coba lagi', () async {
      cloud.rejectWrites = true;
      await state.add(belajar);
      await settle(() => state.syncStatus.value == SyncStatus.failed);
      expect(state.syncStatus.value, SyncStatus.failed);
      expect(state.pendingCount, 1);

      cloud.rejectWrites = false;
      state.retrySync();
      await settle(synced);
      expect(state.syncStatus.value, SyncStatus.synced);
      expect(state.pendingCount, 0);
    });

    test('yang gagal dicoba lagi saat aplikasi dibuka kembali', () async {
      cloud.rejectWrites = true;
      await state.add(belajar);
      await settle(() => state.syncStatus.value == SyncStatus.failed);
      cloud.rejectWrites = false;
      state.refreshToday();
      await settle(synced);
      expect(state.syncStatus.value, SyncStatus.synced);
      expect(cloud.habits, hasLength(1));
    });

    test('offline bila server tidak menjawab sejak awal', () async {
      cloud.online = false;
      final sync = SyncService(
        db,
        cloud,
        timeout: const Duration(milliseconds: 50),
      );
      sync.start('u1', onChanged: () async {});
      expect(sync.status.value, SyncStatus.syncing);
      await settle(() => sync.status.value == SyncStatus.offline);
      expect(sync.status.value, SyncStatus.offline);
      sync.stop();
    });
  });
}
