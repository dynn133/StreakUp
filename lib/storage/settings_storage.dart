import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/quote.dart';

/// Menyimpan pengaturan sederhana dengan shared_preferences.
class SettingsStorage {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString('theme_mode', mode.name);

  /// Memakai tema sistem bila belum pernah disimpan.
  Future<ThemeMode> getThemeMode() async {
    final name = await _prefs.getString('theme_mode');
    return ThemeMode.values.asNameMap()[name] ?? ThemeMode.system;
  }

  Future<void> setLastEmail(String email) =>
      _prefs.setString('last_email', email);

  Future<String> getLastEmail() async =>
      await _prefs.getString('last_email') ?? '';

  Future<void> setReminderOn(bool on) => _prefs.setBool('reminder_on', on);

  Future<bool> getReminderOn() async =>
      await _prefs.getBool('reminder_on') ?? true;

  /// Kutipan disimpan sebagai teks JSON.
  Future<void> setLastQuote(Quote quote) =>
      _prefs.setString('last_quote', jsonEncode(quote.toJson()));

  Future<Quote?> getLastQuote() async {
    final json = await _prefs.getString('last_quote');
    if (json == null) return null;
    return Quote.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }
}
