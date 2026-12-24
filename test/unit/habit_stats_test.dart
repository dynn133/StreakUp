import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/reminder.dart';
import 'package:kebiasaanku/utils/habit_stats.dart';

void main() {
  DateTime dec(int day) => DateTime(2026, 12, day);

  group('countStreak', () {
    test('0 bila belum pernah dicentang', () {
      expect(countStreak({}, dec(24)), 0);
    });

    test('menghitung hari berturut-turut sampai hari ini', () {
      expect(countStreak({dec(22), dec(23), dec(24)}, dec(24)), 3);
    });

    test('tetap ada bila hari ini belum dicentang', () {
      expect(countStreak({dec(22), dec(23)}, dec(24)), 2);
    });

    test('putus bila ada hari yang terlewat', () {
      expect(countStreak({dec(20), dec(21), dec(22)}, dec(24)), 0);
      expect(countStreak({dec(21), dec(22), dec(24)}, dec(24)), 1);
    });

    test('berlanjut melewati pergantian tahun', () {
      final days = {dec(31), DateTime(2027, 1, 1)};
      expect(countStreak(days, DateTime(2027, 1, 1)), 2);
    });
  });

  test('longestStreak mengingat rangkaian terpanjang yang sudah putus', () {
    expect(longestStreak({}), 0);
    expect(longestStreak({dec(1), dec(2), dec(3), dec(10), dec(24)}), 3);
    expect(longestStreak({dec(30), dec(31), DateTime(2027, 1, 1)}), 3);
  });

  group('reminderTimes', () {
    const seven = TimeOfDay(hour: 7, minute: 0);
    final morning = DateTime(2026, 12, 31, 6);
    final evening = DateTime(2026, 12, 31, 20);

    test('harian mulai hari ini bila jamnya belum lewat', () {
      final times = reminderTimes(seven, now: morning, doneToday: false);
      expect(times.single, (
        time: DateTime(2026, 12, 31, 7),
        repeat: ReminderRepeat.daily,
      ));
    });

    test('harian mulai besok bila jamnya sudah lewat', () {
      for (final done in [true, false]) {
        final times = reminderTimes(seven, now: evening, doneToday: done);
        expect(times.single, (
          time: DateTime(2027, 1, 1, 7),
          repeat: ReminderRepeat.daily,
        ));
      }
    });

    test('melewati hari ini bila sudah dicentang, lalu muncul setiap hari', () {
      final times = reminderTimes(seven, now: morning, doneToday: true);
      expect(times.map((t) => t.time), [
        for (var i = 1; i <= 7; i++) DateTime(2026, 12, 31 + i, 7),
      ]);
      // Hari ini (Kamis) tidak boleh diulang mingguan, karena plugin akan
      // memunculkannya hari ini juga.
      final weekly = times.where((t) => t.repeat == ReminderRepeat.weekly);
      expect(weekly.map((t) => t.time.weekday).toSet(), hasLength(6));
      expect(
        weekly.map((t) => t.time.weekday),
        isNot(contains(morning.weekday)),
      );
      expect(times.last.repeat, ReminderRepeat.once);
    });
  });

  test('weekOf berisi Senin sampai Minggu, juga saat berganti tahun', () {
    final week = weekOf(DateTime(2027, 1, 1));
    expect(week.length, 7);
    expect(week.first, dec(28));
    expect(week.last, DateTime(2027, 1, 3));
  });
}
