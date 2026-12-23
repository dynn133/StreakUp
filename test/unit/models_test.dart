import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/models/habit_log.dart';

void main() {
  test('Habit tetap sama setelah toJson dan fromJson', () {
    const habit = Habit(
      id: 'a',
      name: 'Belajar',
      targetPerWeek: 5,
      reminderMinutes: 390,
    );
    final copy = Habit.fromJson(habit.toJson());
    expect(copy.toJson(), habit.toJson());
    expect(copy.reminderLabel, '06.30');
  });

  test('Habit tanpa pengingat', () {
    const habit = Habit(id: 'a', name: 'Tidur', targetPerWeek: 7);
    expect(Habit.fromJson(habit.toJson()).reminderMinutes, isNull);
    expect(habit.reminderLabel, 'Tanpa pengingat');
  });

  test('HabitLog menyimpan tanggal tanpa jam', () {
    final log = HabitLog(
      habitId: 'a',
      date: DateTime(2026, 1, 5, 23, 59),
      done: true,
    );
    expect(log.toJson()['date'], '2026-01-05');
    expect(HabitLog.fromJson(log.toJson()).date, DateTime(2026, 1, 5));
  });
}
