import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/state/settings_state.dart';
import 'package:kebiasaanku/storage/settings_storage.dart';

import '../helpers/test_app.dart';

void main() {
  late SettingsState state;
  late int notified;

  setUp(() {
    notified = 0;
    state = makeSettings()..addListener(() => notified++);
  });

  test('mengganti tema memberi tahu tampilan satu kali', () {
    state.setThemeMode(ThemeMode.dark);
    expect(state.themeMode, ThemeMode.dark);
    expect(notified, 1);
  });

  test('tema dan email terbaca lagi setelah aplikasi dibuka ulang', () async {
    state.setThemeMode(ThemeMode.dark);
    state.rememberEmail('a@contoh.com');
    state.setReminderOn(false);

    final reopened = SettingsState(SettingsStorage());
    await reopened.load();
    expect(reopened.themeMode, ThemeMode.dark);
    expect(reopened.lastEmail, 'a@contoh.com');
    expect(reopened.reminderOn, isFalse);
  });

  test('memilih tema yang sama tidak memberi tahu tampilan', () {
    state.setThemeMode(ThemeMode.system);
    expect(notified, 0);
  });
}
