import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/state/settings_state.dart';
import 'package:provider/provider.dart';

import '../helpers/profile.dart';
import '../helpers/test_app.dart';

/// Membuka semua halaman pada berbagai layar, ukuran huruf, dan tema.
void main() {
  // Nama panjang tanpa spasi adalah kasus terburuk untuk tata letak.
  const longHabit = Habit(
    id: 'panjang',
    name: 'Membacabukupelajaranselamatigapuluhmenit',
    category: HabitCategory.membaca,
    targetPerWeek: 7,
    reminder: TimeOfDay(hour: 19, minute: 30),
  );

  /// Memeriksa bagian atas sampai bawah halaman yang sedang tampil.
  Future<void> check(WidgetTester tester, String page) async {
    expect(tester.takeException(), isNull, reason: page);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    final scrollable = find.byType(Scrollable).hitTestable();
    if (scrollable.evaluate().isNotEmpty) {
      await tester.drag(scrollable.first, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$page bagian bawah');
      await tester.drag(scrollable.first, const Offset(0, 3000));
      await tester.pumpAndSettle();
    }
  }

  Future<void> back(WidgetTester tester) async {
    await tester.pageBack();
    await tester.pumpAndSettle();
  }

  for (final (size, scale, theme) in [
    (const Size(320, 568), 2.0, ThemeMode.dark),
    (const Size(360, 740), 1.3, ThemeMode.light),
    (const Size(411, 914), 1.0, ThemeMode.dark),
    (const Size(740, 360), 1.0, ThemeMode.light),
    (const Size(800, 1280), 1.0, ThemeMode.light),
  ]) {
    testWidgets('semua halaman muat: ${size.width.round()}x'
        '${size.height.round()}, huruf $scale, ${theme.name}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await openApp(tester, habits: await makeHabits([longHabit, belajar]));
      tester
          .element(find.byType(Scaffold))
          .read<SettingsState>()
          .setThemeMode(theme);
      await tester.pumpAndSettle();
      await check(tester, 'Login');

      await tester.ensureVisible(find.text('Belum punya akun? Daftar'));
      await tester.tap(find.text('Belum punya akun? Daftar'));
      await tester.pumpAndSettle();
      await check(tester, 'Daftar');
      await back(tester);

      await tester.enterText(find.byType(TextFormField).at(0), 'a@contoh.com');
      await tester.enterText(find.byType(TextFormField).at(1), 'rahasia');
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
      await check(tester, 'Beranda');

      await scrollTo(tester, find.byTooltip('Kirim kutipan'));
      await tester.tap(find.byTooltip('Kirim kutipan'));
      await tester.pumpAndSettle();
      await check(tester, 'Kirim kutipan');
      await back(tester);

      for (final tab in ['Statistik', 'Profil', 'Kebiasaan']) {
        await tester.tap(
          find.descendant(
            of: find.byType(BottomNavigationBar),
            matching: find.text(tab),
          ),
        );
        await tester.pumpAndSettle();
        await check(tester, tab);
      }

      await tester.tap(find.text(longHabit.name));
      await tester.pumpAndSettle();
      await check(tester, 'Detail');
      await tester.tap(find.byTooltip('Edit'));
      await tester.pumpAndSettle();
      await check(tester, 'Edit kebiasaan');
    });
  }
}
