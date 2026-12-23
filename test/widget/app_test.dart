import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/main.dart';
import 'package:kebiasaanku/storage/preferences_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_api.dart';
import '../helpers/fake_auth_service.dart';
import '../helpers/fake_habit_cloud.dart';
import '../helpers/fake_habit_storage.dart';
import '../helpers/fake_push_service.dart';

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('email')), 'a@contoh.com');
  await tester.enterText(find.byKey(const Key('password')), 'rahasia');
  await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
  await tester.pumpAndSettle();
}

Future<void> _addHabit(WidgetTester tester, String name) async {
  await tester.tap(find.text('Buat kebiasaan'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('habitName')), name);
  await tester.tap(find.text('Simpan'));
  await tester.pumpAndSettle();
}

void main() {
  late FakeServer server;
  late FakePushService push;

  setUp(() {
    server = FakeServer();
    push = FakePushService();
  });

  // Layar kecil (360 x 640) agar overflow ikut terdeteksi.
  Future<void> start(WidgetTester tester, {String? error}) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      KebiasaanKuApp(
        authService: FakeAuthService(error: error),
        apiService: server.api,
        habitStorage: FakeHabitStorage(),
        habitCloud: FakeHabitCloud(),
        pushService: push,
        preferences: await PreferencesStorage.open(),
      ),
    );
    await tester.pump(); // Sesi tersimpan selesai diperiksa.
  }

  testWidgets('form login menolak isian yang salah', (tester) async {
    await start(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Masukkan email yang benar'), findsOneWidget);
    expect(find.text('Minimal 6 karakter'), findsOneWidget);
  });

  testWidgets('login gagal menampilkan pesan', (tester) async {
    await start(tester, error: 'Email atau kata sandi salah.');
    await _signIn(tester);
    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
  });

  testWidgets('daftar akun langsung masuk ke Beranda', (tester) async {
    await start(tester);
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('email')), 'a@contoh.com');
    await tester.enterText(find.byKey(const Key('password')), 'rahasia');
    await tester.enterText(find.byKey(const Key('confirmPassword')), 'rahasia');
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pumpAndSettle();
    expect(find.text('Hari ini'), findsOneWidget);
  });

  testWidgets('tambah kebiasaan lalu centang', (tester) async {
    await start(tester);
    await _signIn(tester);
    await _addHabit(tester, 'Membaca');
    expect(find.text('0 dari 1 selesai'), findsOneWidget);
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    expect(find.text('1 dari 1 selesai'), findsOneWidget);
    expect(find.text('Beruntun 1 hari'), findsOneWidget);
  });

  testWidgets('buka detail, edit, lalu hapus kebiasaan', (tester) async {
    await start(tester);
    await _signIn(tester);
    await _addHabit(tester, 'Membaca');
    await tester.tap(find.text('Kebiasaan'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Membaca'));
    await tester.pumpAndSettle();
    expect(find.text('Detail kebiasaan'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('habitName')), 'Menulis');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Menulis'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Menulis'), findsNothing);
    expect(find.text('Buat kebiasaan'), findsOneWidget);
  });

  testWidgets('statistik, ganti tema, lalu keluar', (tester) async {
    await start(tester);
    await _signIn(tester);
    await _addHabit(tester, 'Membaca');
    await tester.tap(find.text('Statistik'));
    await tester.pumpAndSettle();
    expect(find.textContaining('0 dari 7 hari'), findsOneWidget);

    await tester.tap(find.text('Pengaturan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ikuti sistem'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gelap').last);
    await tester.pumpAndSettle();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(find.text('Tersimpan di cloud'), findsOneWidget);
    expect(push.activeUid, 'uid-a@contoh.com');

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(push.activeUid, isNull);
    expect(find.widgetWithText(FilledButton, 'Masuk'), findsOneWidget);
  });

  testWidgets('offline: pesan kutipan dan kirim ulang', (tester) async {
    server.online = false;
    await start(tester);
    await _signIn(tester);
    expect(find.textContaining('Tidak dapat terhubung'), findsOneWidget);
    await _addHabit(tester, 'Membaca');
    expect(find.text('1 kebiasaan belum terkirim'), findsOneWidget);

    server.online = true;
    await tester.tap(find.text('Kirim ulang'));
    await tester.tap(find.byTooltip('Muat kutipan lain'));
    await tester.pumpAndSettle();
    expect(find.textContaining('belum terkirim'), findsNothing);
    expect(find.text('Terus maju'), findsOneWidget);
  });

  testWidgets('pesan push tampil saat aplikasi dibuka', (tester) async {
    await start(tester);
    await _signIn(tester);
    push.controller.add((title: 'Pengingat', body: 'Waktunya membaca'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Waktunya membaca'), findsOneWidget);
  });
}
