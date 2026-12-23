import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  Future<void> openProfile(WidgetTester tester) async {
    await login(tester);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
  }

  testWidgets('memilih Gelap mengubah tema aplikasi', (tester) async {
    await openProfile(tester);
    await tester.tap(find.text('Gelap'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('Batal pada dialog tetap di halaman Profil', (tester) async {
    await openProfile(tester);
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari aplikasi?'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari aplikasi?'), findsNothing);
    expect(find.text('Tema'), findsOneWidget);
  });

  testWidgets('Keluar pada dialog kembali ke login', (tester) async {
    await openProfile(tester);
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Keluar'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum punya akun? Daftar'), findsOneWidget);
    // Email yang tadi dipakai masuk sudah terisi lagi.
    expect(find.text('a@contoh.com'), findsOneWidget);
  });
}
