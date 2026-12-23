import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('login menolak form kosong', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Kata sandi minimal 6 karakter'), findsOneWidget);
  });

  testWidgets('daftar menolak kata sandi yang berbeda', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(2), 'rahasia');
    await tester.enterText(find.byType(TextFormField).at(3), 'berbeda');
    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pump();

    expect(find.text('Kata sandi tidak sama'), findsOneWidget);
  });

  testWidgets('kedua kata sandi di Daftar bisa ditampilkan', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    bool hidden(int index) =>
        tester.widget<TextField>(find.byType(TextField).at(index)).obscureText;

    // Setiap tombol yang ditekan berubah menjadi "Sembunyikan".
    for (final index in [2, 3]) {
      expect(hidden(index), isTrue);
      await tester.ensureVisible(find.byTooltip('Tampilkan').first);
      await tester.tap(find.byTooltip('Tampilkan').first);
      await tester.pump();
      expect(hidden(index), isFalse);
    }
  });

  testWidgets('tombol mata menampilkan dan menyembunyikan kata sandi', (
    tester,
  ) async {
    await openApp(tester);
    bool hidden() =>
        tester.widget<TextField>(find.byType(TextField).at(1)).obscureText;
    expect(hidden(), isTrue);

    await tester.tap(find.byTooltip('Tampilkan'));
    await tester.pump();
    expect(hidden(), isFalse);

    await tester.tap(find.byTooltip('Sembunyikan'));
    await tester.pump();
    expect(hidden(), isTrue);
  });
}
