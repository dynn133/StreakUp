import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('empat menu bawah membuka halamannya', (tester) async {
    await login(tester);
    expect(find.text('0 dari 2 selesai'), findsOneWidget);

    await tester.tap(find.text('Kebiasaan'));
    await tester.pumpAndSettle();
    expect(find.text('Belajar 30 menit'), findsOneWidget);

    await tester.tap(find.text('Statistik'));
    await tester.pumpAndSettle();
    expect(find.text('Centang minggu ini'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Tema'), findsOneWidget);
  });

  testWidgets('tampilan muat di layar kecil dengan huruf besar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await login(tester);
    for (final menu in ['Kebiasaan', 'Statistik', 'Profil']) {
      await tester.tap(find.text(menu).last);
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });
}
