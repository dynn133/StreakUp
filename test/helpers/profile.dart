import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/services/reminder_service.dart';
import 'package:kebiasaanku/state/habit_state.dart';

import 'fake_services.dart';
import 'test_app.dart';

/// Masuk lalu membuka tab Profil.
Future<void> openProfile(
  WidgetTester tester, {
  HabitState? habits,
  ReminderService? reminders,
  FakeCloud? cloud,
}) async {
  await login(tester, habits: habits, reminders: reminders, cloud: cloud);
  await tester.tap(find.text('Profil'));
  await tester.pumpAndSettle();
}

/// Menggulir halaman yang sedang tampil sampai [finder] terlihat.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    150,
    scrollable: find
        .descendant(
          of: find.byType(ListView).hitTestable(),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}
