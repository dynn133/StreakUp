import 'package:flutter/material.dart' show TimeOfDay;

const _days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

const _months = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Contoh hasil: Kamis, 24 Desember 2026.
String longDate(DateTime date) =>
    '${_days[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]} '
    '${date.year}';

/// Sapaan sesuai jam.
String greeting(DateTime time) => switch (time.hour) {
  >= 4 && < 11 => 'Selamat pagi',
  >= 11 && < 15 => 'Selamat siang',
  >= 15 && < 18 => 'Selamat sore',
  _ => 'Selamat malam',
};

String dayName(DateTime date) => _days[date.weekday - 1];

/// Contoh hasil: 05:30.
String formatTime(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';
