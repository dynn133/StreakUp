import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/services/sync_service.dart';
import 'package:kebiasaanku/state/settings_state.dart';
import 'package:kebiasaanku/utils/app_info.dart';
import 'package:kebiasaanku/widgets/profile_stats.dart';
import 'package:provider/provider.dart';

import '../helpers/fake_database.dart';
import '../helpers/fake_services.dart';
import '../helpers/profile.dart';
import '../helpers/test_app.dart';

void main() {
  group('statistik', () {
    Finder inStats(String text) => find.descendant(
      of: find.byType(ProfileStats),
      matching: find.text(text),
    );

    testWidgets('dihitung dari data kebiasaan', (tester) async {
      final habits = await makeHabits();
      for (final day in [20, 21, 22, 24]) {
        await habits.toggle('belajar', DateTime(2026, 12, day));
      }
      await habits.toggle('olahraga', thursday);
      await openProfile(tester, habits: habits);

      expect(inStats('2'), findsOneWidget);
      expect(inStats('5'), findsOneWidget);
      expect(inStats('3 hari'), findsOneWidget);

      // Ikut berubah saat datanya berubah.
      await habits.toggle('belajar', DateTime(2026, 12, 23));
      await tester.pump();
      expect(inStats('6'), findsOneWidget);
      expect(inStats('5 hari'), findsOneWidget);
    });

    testWidgets('nol bila belum ada kebiasaan', (tester) async {
      await openProfile(tester, habits: await makeHabits([]));
      expect(inStats('0'), findsNWidgets(2));
      expect(inStats('0 hari'), findsOneWidget);
    });
  });

  group('ubah profil', () {
    Future<void> save(
      WidgetTester tester,
      List<String> values, {
      FakeCloud? cloud,
    }) async {
      await openProfile(tester, cloud: cloud);
      await tester.tap(find.byTooltip('Ubah profil'));
      await tester.pumpAndSettle();
      for (final (index, value) in values.indexed) {
        await tester.enterText(find.byType(TextFormField).at(index), value);
      }
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
    }

    testWidgets('akun lama bisa mengisi username dan umur', (tester) async {
      final cloud = FakeCloud();
      await openProfile(tester, cloud: cloud);
      expect(find.text('Username dan umur belum diisi'), findsOneWidget);

      await save(tester, ['  zahra  ', 'Zahra.F', '21'], cloud: cloud);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('zahra'), findsOneWidget);
      expect(find.text('Z'), findsOneWidget);
      expect(find.text('@zahra.f • 21 tahun'), findsOneWidget);
      expect(find.text('Profil diperbarui'), findsOneWidget);

      // Saat dibuka lagi, isinya sudah terisi data yang tersimpan.
      await tester.tap(find.byTooltip('Ubah profil'));
      await tester.pumpAndSettle();
      expect(find.text('zahra.f'), findsOneWidget);
      expect(find.text('21'), findsOneWidget);
    });

    testWidgets('isian kosong ditolak', (tester) async {
      await save(tester, ['   ', '', '']);
      expect(find.text('Nama wajib diisi'), findsOneWidget);
      expect(find.text('Username wajib diisi'), findsOneWidget);
      expect(find.text('Umur wajib diisi'), findsOneWidget);
    });

    testWidgets('gagal menampilkan pesan dan dialog tetap terbuka', (
      tester,
    ) async {
      await save(tester, ['Tanpa Internet', 'udin', '20']);
      expect(find.text('Tidak ada koneksi internet.'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('server menolak tidak dianggap berhasil', (tester) async {
      final cloud = FakeCloud()..rejectWrites = true;
      await save(tester, ['Udin', 'udin', '20'], cloud: cloud);
      expect(
        find.text('Profil gagal disimpan. Coba lagi nanti.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.text('Username dan umur belum diisi'), findsOneWidget);
    });
  });

  testWidgets('kartu mengikuti status sinkronisasi', (tester) async {
    final sync = FakeSync();
    final habits = await openHabits(FakeDatabase([belajar]), sync: sync);
    await openProfile(tester, habits: habits);
    expect(find.text('Semua perubahan sudah terkirim'), findsOneWidget);
    expect(find.byTooltip('Coba lagi'), findsNothing);

    for (final (status, title) in [
      (SyncStatus.syncing, 'Menyinkronkan...'),
      (SyncStatus.offline, 'Sedang offline'),
      (SyncStatus.failed, 'Sinkronisasi gagal'),
    ]) {
      sync.status.value = status;
      await tester.pump();
      expect(find.text(title), findsOneWidget);
      expect(find.text('Semua perubahan sudah terkirim'), findsNothing);
    }

    final before = sync.starts;
    await tester.tap(find.byTooltip('Coba lagi'));
    await tester.pump();
    expect(sync.starts, before + 1);
  });

  group('pengingat', () {
    bool isOn(WidgetTester tester) =>
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value;
    bool savedOn(WidgetTester tester) => tester
        .element(find.byType(SwitchListTile))
        .read<SettingsState>()
        .reminderOn;

    testWidgets('menyimpan pilihan dan menyebut jumlah pengingat', (
      tester,
    ) async {
      const withReminder = Habit(
        id: 'baca',
        name: 'Membaca',
        category: HabitCategory.belajar,
        targetPerWeek: 3,
        reminder: TimeOfDay(hour: 19, minute: 0),
      );
      await openProfile(
        tester,
        habits: await makeHabits([belajar, withReminder]),
      );
      expect(isOn(tester), isTrue);
      expect(find.text('1 kebiasaan diingatkan sesuai jamnya'), findsOneWidget);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(savedOn(tester), isFalse);
      expect(find.text('Semua pengingat dimatikan'), findsOneWidget);
    });

    testWidgets('terlihat mati bila izin notifikasi ditolak', (tester) async {
      await openProfile(
        tester,
        reminders: FakeReminders(allowed: false, grants: false),
      );
      expect(isOn(tester), isFalse);
      expect(find.text('Izin notifikasi belum diberikan'), findsOneWidget);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(isOn(tester), isFalse);
      expect(
        find.text('Izinkan notifikasi lewat pengaturan HP dulu.'),
        findsOneWidget,
      );
    });

    testWidgets('menyala setelah izin diberikan', (tester) async {
      await openProfile(tester, reminders: FakeReminders(allowed: false));
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(isOn(tester), isTrue);
    });
  });

  testWidgets('menampilkan nama, versi, dan penjelasan aplikasi', (
    tester,
  ) async {
    await openProfile(tester);
    await scrollTo(tester, find.text(appDescription));
    expect(find.text(appName), findsOneWidget);
    expect(find.text('Versi $appVersion'), findsOneWidget);
  });

  testWidgets('tidak meluber di layar kecil dengan huruf besar', (
    tester,
  ) async {
    await openProfile(tester);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final (size, scale) in [
      (const Size(320, 568), 1.0),
      (const Size(320, 568), 2.0),
      (const Size(360, 800), 1.3),
      (const Size(800, 360), 1.0),
    ]) {
      tester.view.physicalSize = size;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await tester.pumpAndSettle();
      // Overflow akan membuat test gagal selama halaman digulir.
      await scrollTo(tester, find.text('Keluar'));
      expect(tester.takeException(), isNull, reason: '$size x$scale');
      await tester.drag(find.text('Keluar'), const Offset(0, 3000));
      await tester.pumpAndSettle();
    }
  });
}
