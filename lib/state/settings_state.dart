import 'package:flutter/material.dart';

import '../storage/settings_storage.dart';

/// Pengaturan aplikasi: tema, pengingat, dan email terakhir.
class SettingsState extends ChangeNotifier {
  SettingsState(this._storage);

  final SettingsStorage _storage;

  ThemeMode _themeMode = ThemeMode.system;
  String _lastEmail = '';
  bool _reminderOn = true;

  ThemeMode get themeMode => _themeMode;
  String get lastEmail => _lastEmail;
  bool get reminderOn => _reminderOn;

  /// Dipanggil sekali di main.dart sebelum aplikasi tampil, jadi tidak perlu
  /// notifyListeners().
  Future<void> load() async {
    _themeMode = await _storage.getThemeMode();
    _lastEmail = await _storage.getLastEmail();
    _reminderOn = await _storage.getReminderOn();
  }

  /// Tampilan diubah dulu, lalu disimpan tanpa membuat pengguna menunggu.
  void setThemeMode(ThemeMode mode) {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    _storage.setThemeMode(mode);
  }

  void setReminderOn(bool on) {
    _reminderOn = on;
    notifyListeners();
    _storage.setReminderOn(on);
  }

  /// Tidak perlu notifyListeners() karena hanya dibaca saat login dibuka.
  void rememberEmail(String email) {
    _lastEmail = email;
    _storage.setLastEmail(email);
  }
}
