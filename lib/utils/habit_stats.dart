import 'package:flutter/material.dart' show TimeOfDay;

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

/// Waktu pengingat berikutnya: hari ini, atau besok bila jamnya sudah lewat
/// atau kebiasaannya sudah dicentang hari ini.
DateTime nextReminder(
  TimeOfDay time, {
  required DateTime now,
  required bool doneToday,
}) {
  final today = DateTime(now.year, now.month, now.day, time.hour, time.minute);
  if (!doneToday && today.isAfter(now)) return today;
  return DateTime(now.year, now.month, now.day + 1, time.hour, time.minute);
}

DateTime _dayBefore(DateTime day) => DateTime(day.year, day.month, day.day - 1);
