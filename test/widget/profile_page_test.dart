import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/profile.dart';

void main() {
  /// Layar test pendek, jadi tombol Keluar perlu digulir dulu.
  Future<void> tapLogout(WidgetTester tester) async {
    await scrollTo(tester, find.text('Keluar'));
    await tester.tap(find.text('Keluar'));
  }

  testWidgets('memilih Gelap mengubah tema aplikasi', (tester) async {
    await openProfile(tester);
    await tester.tap(find.text('Gelap'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);

    // Temanya berlaku di semua tab, bukan hanya di Profil.
    for (final tab in ['Beranda', 'Kebiasaan', 'Statistik', 'Profil']) {
      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text(tab),
        ),
      );
      await tester.pumpAndSettle();
      final page = tester.element(find.byType(ListView).hitTestable().first);
      expect(Theme.of(page).brightness, Brightness.dark, reason: tab);
    }
  });

  testWidgets('Batal pada dialog tetap di halaman Profil', (tester) async {
    await openProfile(tester);
    await tapLogout(tester);
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari aplikasi?'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari aplikasi?'), findsNothing);
    expect(find.text('Tentang aplikasi'), findsOneWidget);
  });

  testWidgets('Keluar pada dialog kembali ke login', (tester) async {
    await openProfile(tester);
    await tapLogout(tester);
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
