import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/quote.dart';

/// Pembungkus shared_preferences untuk data kecil dan pengaturan.
class PreferencesStorage {
  const PreferencesStorage(this._prefs);

  static const _themeKey = 'theme_mode';
  static const _reminderKey = 'reminder_enabled';
  static const _quoteKey = 'last_quote';

  final SharedPreferences _prefs;

  static Future<PreferencesStorage> open() async =>
      PreferencesStorage(await SharedPreferences.getInstance());

  ThemeMode get themeMode =>
      ThemeMode.values.asNameMap()[_prefs.getString(_themeKey)] ??
      ThemeMode.system;

  Future<void> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeKey, mode.name);

  bool get reminderEnabled => _prefs.getBool(_reminderKey) ?? true;

  Future<void> saveReminderEnabled(bool value) =>
      _prefs.setBool(_reminderKey, value);

  Quote? get lastQuote {
    final raw = _prefs.getString(_quoteKey);
    if (raw == null) return null;
    return Quote.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveLastQuote(Quote quote) =>
      _prefs.setString(_quoteKey, jsonEncode(quote.toJson()));
}
