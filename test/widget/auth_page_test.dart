import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/app_user.dart';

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
    await tester.enterText(find.byType(TextFormField).at(4), 'rahasia');
    await tester.enterText(find.byType(TextFormField).at(5), 'berbeda');
    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pump();

    expect(find.text('Kata sandi tidak sama'), findsOneWidget);
  });

  testWidgets('daftar memeriksa username dan umur', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), 'u din');
    await tester.enterText(find.byType(TextFormField).at(2), '3');
    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pump();

    expect(
      find.text('Isi 3 sampai 20 huruf, angka, titik, atau garis bawah'),
      findsOneWidget,
    );
    expect(find.text('Umur harus 5 sampai 120 tahun'), findsOneWidget);
  });

  testWidgets('kedua kata sandi di Daftar bisa ditampilkan', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    bool hidden(int index) =>
        tester.widget<TextField>(find.byType(TextField).at(index)).obscureText;

    // Setiap tombol yang ditekan berubah menjadi "Sembunyikan".
    for (final index in [4, 5]) {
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

  testWidgets('login dengan sandi salah menampilkan pesan', (tester) async {
    await openApp(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'a@contoh.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'salahsekali');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('sesi yang masih ada langsung membuka Beranda', (tester) async {
    await openApp(
      tester,
      signedIn: const AppUser(id: 'u1', name: 'Udin', email: 'a@contoh.com'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kebiasaan hari ini'), findsOneWidget);
  });

  group('daftar', () {
    Future<void> register(WidgetTester tester, String email) async {
      await openApp(tester);
      await tester.tap(find.text('Belum punya akun? Daftar'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      for (final (index, text) in [
        'Udin',
        'Udin_01',
        '20',
        email,
        'rahasia',
        'rahasia',
      ].indexed) {
        await tester.enterText(fields.at(index), text);
      }
      await tester.ensureVisible(find.text('Daftar'));
      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle();
    }

    testWidgets('berhasil langsung membuka Beranda', (tester) async {
      await register(tester, 'baru@contoh.com');
      expect(find.text('Buat akun'), findsNothing);
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Udin'), findsOneWidget);
      expect(find.text('baru@contoh.com'), findsOneWidget);
      expect(find.text('@udin_01 • 20 tahun'), findsOneWidget);
    });

    testWidgets('email yang sudah dipakai ditolak', (tester) async {
      await register(tester, 'ada@contoh.com');
      expect(find.text('Email sudah terdaftar.'), findsOneWidget);
      expect(find.text('Buat akun'), findsOneWidget);
    });
  });
}
