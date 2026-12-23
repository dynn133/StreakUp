import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/state/settings_state.dart';
import 'package:kebiasaanku/storage/preferences_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('pengaturan tersimpan dan terbaca kembali', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await PreferencesStorage.open();
    final state = SettingsState(preferences);
    expect(state.themeMode, ThemeMode.system);
    await state.setThemeMode(ThemeMode.dark);
    await state.setReminderEnabled(false);

    final reopened = SettingsState(preferences);
    expect(reopened.themeMode, ThemeMode.dark);
    expect(reopened.reminderEnabled, isFalse);
  });
}
