import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kebiasaanku/models/app_user.dart';
import 'package:kebiasaanku/services/sync_service.dart';
import 'package:kebiasaanku/state/habit_state.dart';
import 'package:kebiasaanku/storage/database_helper.dart';
import 'package:sqflite/sqflite.dart';

import '../test/helpers/fake_services.dart';
import '../test/helpers/test_app.dart';

/// Menguji alur utama di HP dengan SQLite dan sinkronisasi sungguhan.
///
/// Akun dan servernya tiruan, dan databasenya di folder sementara. Jadi data
/// asli pengguna tidak tersentuh.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final db = DatabaseHelper.instance;
  late Directory folder;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('kebiasaanku_uji');
    await databaseFactory.setDatabasesPath(folder.path);
  });

  tearDown(() async {
    await db.close();
    await folder.delete(recursive: true);
  });

  testWidgets('daftar, tambah, centang, buka ulang, lalu keluar', (
    tester,
  ) async {
    final cloud = FakeCloud();
    HabitState makeState() =>
        HabitState(db, SyncService(db, cloud), clock: () => thursday);

    // Daftar akun baru.
    await openApp(tester, habits: makeState());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Udin');
    await tester.enterText(fields.at(1), 'udin');
    await tester.enterText(fields.at(2), '20');
    await tester.enterText(fields.at(3), 'udin@contoh.com');
    await tester.enterText(fields.at(4), 'rahasia');
    await tester.enterText(fields.at(5), 'rahasia');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Daftar'));
    await waitFor(tester, find.text('Tambah kebiasaan'));

    // Tambah kebiasaan, lalu centang.
    await tapVisible(tester, find.text('Tambah kebiasaan'));
    await tester.enterText(find.byType(TextFormField), 'Membaca buku');
    await tapVisible(tester, find.text('Simpan'));
    await waitFor(tester, find.text('0 dari 1 selesai'));
    await tapVisible(tester, find.byTooltip('Tandai selesai'));
    await waitFor(tester, find.text('1 dari 1 selesai'));

    // Tutup, lalu buka lagi. Datanya dibaca dari SQLite.
    await tester.pumpWidget(const SizedBox());
    await openApp(
      tester,
      habits: makeState(),
      signedIn: const AppUser(id: 'u1', name: 'Udin', email: 'udin@contoh.com'),
    );
    await waitFor(tester, find.text('1 dari 1 selesai'));
    expect(find.text('Membaca buku'), findsOneWidget);
    expect(cloud.habits.values.single.name, 'Membaca buku');
    expect(cloud.checks.values.single.done, isTrue);

    // Keluar dari akun.
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Keluar'));
    await tester.tap(find.text('Keluar').last);
    await waitFor(tester, find.text('Belum punya akun? Daftar'));
  });
}

/// Menutup keyboard, menggulir sampai [finder] terlihat, lalu menekannya.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  // Keyboard HP butuh waktu untuk turun dan menggeser tampilan.
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (i > 5 && tester.view.viewInsets.bottom == 0) break;
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Menunggu [finder] muncul, karena SQLite di HP butuh waktu.
Future<void> waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100; i++) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.pump(const Duration(milliseconds: 100));
  }
  final texts = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data);
  fail('Tidak muncul: $finder\nTulisan di layar: ${texts.join(' | ')}');
}
