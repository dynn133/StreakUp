import 'package:flutter/material.dart';

import '../storage/preferences_storage.dart';

/// State pengaturan aplikasi, tersimpan di shared_preferences.
class SettingsState extends ChangeNotifier {
  SettingsState(this._storage)
    : _themeMode = _storage.themeMode,
      _reminderEnabled = _storage.reminderEnabled;

  final PreferencesStorage _storage;
  ThemeMode _themeMode;
  bool _reminderEnabled;

  ThemeMode get themeMode => _themeMode;
  bool get reminderEnabled => _reminderEnabled;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(mode);
  }

  Future<void> setReminderEnabled(bool value) async {
    if (value == _reminderEnabled) return;
    _reminderEnabled = value;
    notifyListeners();
    await _storage.saveReminderEnabled(value);
  }
}
