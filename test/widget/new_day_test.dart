import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/state/habit_state.dart';

import '../helpers/fake_database.dart';
import '../helpers/fake_services.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('Beranda mulai dari nol saat dibuka lagi keesokan harinya', (
    tester,
  ) async {
    var now = thursday;
    final habits = HabitState(
      FakeDatabase([belajar]),
      FakeSync(),
      clock: () => now,
    );
    await login(tester, habits: habits);
    await tester.tap(find.byTooltip('Tandai selesai'));
    await tester.pump();
    expect(find.text('1 dari 1 selesai'), findsOneWidget);

    // Aplikasi ditinggal di belakang layar sampai hari berganti.
    for (final status in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(status);
    }
    now = now.add(const Duration(days: 1));
    for (final status in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(status);
    }
    await tester.pump();
    expect(find.text('0 dari 1 selesai'), findsOneWidget);
  });

  testWidgets('Beranda berganti hari walaupun aplikasi terus dibuka', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 24, 23, 59);
    final habits = HabitState(
      FakeDatabase([belajar]),
      FakeSync(),
      clock: () => now,
    );
    await login(tester, habits: habits);
    await tester.tap(find.byTooltip('Tandai selesai'));
    await tester.pump();
    expect(find.text('1 dari 1 selesai'), findsOneWidget);

    now = DateTime(2026, 12, 25, 0, 1);
    await tester.pump(const Duration(minutes: 2));
    expect(find.text('0 dari 1 selesai'), findsOneWidget);
  });
}
