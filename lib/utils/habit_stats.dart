import 'dart:math';

import 'package:flutter/material.dart' show TimeOfDay;

import '../models/reminder.dart';

/// Membuang jam agar dua waktu pada hari yang sama dianggap sama.
DateTime dateOnly(DateTime time) => DateTime(time.year, time.month, time.day);

/// Tujuh tanggal dalam minggu yang sama dengan [date], dari Senin.
List<DateTime> weekOf(DateTime date) {
  final monday = date.day - (date.weekday - 1);
  return [
    for (var i = 0; i < 7; i++) DateTime(date.year, date.month, monday + i),
  ];
}

/// Menghitung berapa hari berturut-turut kebiasaan dicentang.
///
/// Bila hari ini belum dicentang, hitungan dimulai dari kemarin. Jadi streak
/// tidak langsung hilang sebelum hari ini berakhir.
int countStreak(Set<DateTime> doneDays, DateTime today) {
  var day = dateOnly(today);
  if (!doneDays.contains(day)) day = _dayBefore(day);

  var streak = 0;
  while (doneDays.contains(day)) {
    streak++;
    day = _dayBefore(day);
  }
  return streak;
}

/// Streak terpanjang yang pernah dicapai, walaupun sekarang sudah putus.
int longestStreak(Set<DateTime> doneDays) {
  var longest = 0;
  for (final day in doneDays) {
    // Cukup dihitung dari hari terakhir setiap rangkaian.
    final nextDay = DateTime(day.year, day.month, day.day + 1);
    if (doneDays.contains(nextDay)) continue;
    longest = max(longest, countStreak(doneDays, day));
  }
  return longest;
}

/// Jadwal pengingat supaya kebiasaan yang sudah dicentang hari ini tidak
/// diingatkan lagi sampai besok.
///
/// Biasanya cukup satu jadwal harian. Jadwal harian selalu dimulai dari jam
/// terdekat dan tidak bisa melewati hari ini. Jadi bila hari ini harus dilewati,
/// dipakai enam jadwal mingguan untuk hari lainnya, ditambah satu kali pada hari
/// yang sama minggu depan. Jadwalnya disusun ulang setiap aplikasi dibuka.
List<ReminderTime> reminderTimes(
  TimeOfDay time, {
  required DateTime now,
  required bool doneToday,
}) {
  DateTime inDays(int days) =>
      DateTime(now.year, now.month, now.day + days, time.hour, time.minute);

  final stillAhead = inDays(0).isAfter(now);
  if (!stillAhead) return [(time: inDays(1), repeat: ReminderRepeat.daily)];
  if (!doneToday) return [(time: inDays(0), repeat: ReminderRepeat.daily)];
  return [
    for (var i = 1; i <= 6; i++)
      (time: inDays(i), repeat: ReminderRepeat.weekly),
    (time: inDays(7), repeat: ReminderRepeat.once),
  ];
}

DateTime _dayBefore(DateTime day) => DateTime(day.year, day.month, day.day - 1);
