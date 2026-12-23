import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kebiasaanku/main.dart' as app;
import 'package:kebiasaanku/storage/habit_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Menunggu [finder] muncul; dipakai karena jaringan dan SQLite asli
/// membutuhkan waktu yang tidak tentu.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 200; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Tidak muncul: $finder');
}

/// Melepas seluruh aplikasi, lalu menjalankannya lagi dengan state baru.
Future<void> _restart(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await app.main();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Jalankan hanya dengan Firebase Emulator; lihat README.
  testWidgets('daftar, simpan, buka ulang, dan pulih dari cloud', (
    tester,
  ) async {
    expect(
      const bool.fromEnvironment('USE_EMULATOR'),
      isTrue,
      reason: 'Tambahkan --dart-define=USE_EMULATOR=true',
    );
    final email = 'uji${DateTime.now().millisecondsSinceEpoch}@contoh.com';
    await app.main();
    await _waitFor(tester, find.text('Belum punya akun? Daftar'));
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('email')), email);
    await tester.enterText(find.byKey(const Key('password')), 'rahasia');
    await tester.enterText(find.byKey(const Key('confirmPassword')), 'rahasia');
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));

    await _waitFor(tester, find.text('Buat kebiasaan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat kebiasaan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('habitName')), 'Membaca');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile));
    await _waitFor(tester, find.text('1 dari 1 selesai'));

    // Sesi tetap aktif: tidak perlu masuk lagi.
    await _restart(tester);
    await _waitFor(tester, find.text('1 dari 1 selesai'));

    // Tunggu semua perubahan diterima Firestore.
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final db = HabitDatabase();
    for (var i = 0; i < 100; i++) {
      if ((await db.pendingChanges(uid)).isEmpty) break;
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect((await db.pendingChanges(uid)).isEmpty, isTrue);

    // Kosongkan SQLite seperti perangkat baru: data harus pulih dari cloud.
    await tester.pumpWidget(const SizedBox());
    final raw = await openDatabase(
      p.join(await getDatabasesPath(), 'kebiasaanku.db'),
    );
    await raw.delete('habit_logs');
    await raw.delete('habits');
    await app.main();
    await _waitFor(tester, find.text('1 dari 1 selesai'));
    expect(find.text('Membaca'), findsOneWidget);
    expect(Firebase.apps, hasLength(1));
  });
}
