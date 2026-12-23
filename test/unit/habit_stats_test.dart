import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

  test('nextReminder: hari ini, atau besok bila sudah lewat atau selesai', () {
    const seven = TimeOfDay(hour: 7, minute: 0);
    final morning = DateTime(2026, 12, 31, 6);
    final evening = DateTime(2026, 12, 31, 20);

    expect(
      nextReminder(seven, now: morning, doneToday: false),
      DateTime(2026, 12, 31, 7),
    );
    final tomorrow = DateTime(2027, 1, 1, 7);
    expect(nextReminder(seven, now: morning, doneToday: true), tomorrow);
    expect(nextReminder(seven, now: evening, doneToday: false), tomorrow);
  });

  test('weekOf berisi Senin sampai Minggu, juga saat berganti tahun', () {
    final week = weekOf(DateTime(2027, 1, 1));
    expect(week.length, 7);
    expect(week.first, dec(28));
    expect(week.last, DateTime(2027, 1, 3));
  });
}
