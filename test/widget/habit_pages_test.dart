import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_database.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('menambah kebiasaan pertama dari Beranda', (tester) async {
    await login(tester, habits: await makeHabits([]));
    await tester.tap(find.text('Tambah kebiasaan'));
    await tester.pumpAndSettle();

    // Nama kosong ditolak.
    await tester.ensureVisible(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.text('Nama wajib diisi'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Tidur jam 10');
    await tester.ensureVisible(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Tidur jam 10'), findsOneWidget);
    expect(find.text('0 dari 1 selesai'), findsOneWidget);
  });

  testWidgets('centang di Beranda mengubah ringkasan dan statistik', (
    tester,
  ) async {
    await login(tester);
    await tester.tap(find.byTooltip('Tandai selesai').first);
    await tester.pump();
    expect(find.text('1 dari 2 selesai'), findsOneWidget);
    expect(find.text('1/2 hari, streak 1'), findsOneWidget);

    await tester.tap(find.text('Statistik'));
    await tester.pumpAndSettle();
    expect(find.text('0/2'), findsOneWidget);
    expect(find.byTooltip('Kamis: 1 selesai'), findsOneWidget);
  });

  testWidgets('detail menerima kebiasaan dan bisa mengeditnya', (tester) async {
    await login(tester);
    await tester.tap(find.text('Berolahraga'));
    await tester.pumpAndSettle();
    expect(find.text('Detail'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Lari pagi');
    await tester.ensureVisible(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Lari pagi'), findsOneWidget);
  });

  testWidgets('jam pengingat bisa dipilih dan dihapus', (tester) async {
    await login(tester, habits: await makeHabits([]));
    expect(find.text('Kemajuan hari ini'), findsNothing);
    await tester.tap(find.text('Tambah kebiasaan'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Jam pengingat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jam pengingat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();
    expect(find.text('07:00'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus jam pengingat'));
    await tester.pump();
    expect(find.text('Belum diatur'), findsOneWidget);
  });

  testWidgets('hari terlewat bisa dicentang, hari esok tidak', (tester) async {
    final habits = await makeHabits();
    await login(tester, habits: habits);
    await tester.tap(find.text('Berolahraga'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Rabu'));
    await tester.tap(find.byTooltip('Jumat'));
    await tester.pump();
    expect(habits.doneThisWeek('olahraga'), 1);
    expect(find.text('1/3'), findsOneWidget);
  });

  testWidgets('hapus meminta konfirmasi lebih dulu', (tester) async {
    await login(tester);
    await tester.tap(find.text('Berolahraga'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Berolahraga'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Berolahraga'), findsNothing);
    expect(find.text('0 dari 1 selesai'), findsOneWidget);
  });

  testWidgets('form dan detail muat di layar kecil dengan huruf besar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await login(tester);
    await tester.tap(find.text('Kebiasaan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Belajar 30 menit'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit kebiasaan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('gagal menyimpan memunculkan pesan dan form tetap terbuka', (
    tester,
  ) async {
    final db = FakeDatabase([])..failWrites = true;
    await login(tester, habits: await openHabits(db));
    await tester.tap(find.text('Tambah kebiasaan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Tidur jam 10');
    await tester.ensureVisible(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Gagal menyimpan. Coba lagi.'), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);
  });

  testWidgets('gagal mencentang atau menghapus memunculkan pesan', (
    tester,
  ) async {
    final db = FakeDatabase([belajar]);
    await login(tester, habits: await openHabits(db));
    db.failWrites = true;
    await tester.tap(find.byTooltip('Tandai selesai'));
    await tester.pump();
    expect(find.text('Gagal menyimpan. Coba lagi.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tester.tap(find.text('Belajar 30 menit'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Gagal menyimpan. Coba lagi.'), findsOneWidget);
    expect(find.text('Detail'), findsOneWidget);
  });
}
