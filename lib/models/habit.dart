import 'package:flutter/material.dart';

/// Jenis kebiasaan. Setiap jenis punya nama, ikon, dan warna sendiri.
enum HabitCategory {
  belajar('Belajar', Icons.school_rounded, Color(0xFF3F6FD8)),
  membaca('Membaca', Icons.menu_book_rounded, Color(0xFF8E5BC0)),
  olahraga('Olahraga', Icons.directions_run_rounded, Color(0xFFD9652B)),
  bangunPagi('Bangun pagi', Icons.wb_sunny_rounded, Color(0xFFB98500)),
  minumAir('Minum air', Icons.water_drop_rounded, Color(0xFF1687A7)),
  lainnya('Lainnya', Icons.star_rounded, Color(0xFF00796B));

  const HabitCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

/// Satu kebiasaan milik pengguna.
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.category,
    required this.targetPerWeek,
    this.reminder,
  });

  final String id;
  final String name;
  final HabitCategory category;

  /// Target berapa hari dalam seminggu, dari 1 sampai 7.
  final int targetPerWeek;

  /// Jam pengingat. Bernilai null bila tidak memakai pengingat.
  final TimeOfDay? reminder;

  /// Mengubah object menjadi Map agar bisa disimpan ke SQLite.
  /// Jam pengingat disimpan sebagai jumlah menit sejak pukul 00:00.
  Map<String, Object?> toMap() {
    final time = reminder;
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'target_per_week': targetPerWeek,
      'reminder_minutes': time == null ? null : time.hour * 60 + time.minute,
    };
  }

  /// Kebalikan dari [toMap]: membuat object dari satu baris SQLite.
  factory Habit.fromMap(Map<String, Object?> map) {
    final minutes = map['reminder_minutes'] as int?;
    return Habit(
      id: map['id'] as String,
      name: map['name'] as String,
      category: HabitCategory.values.byName(map['category'] as String),
      targetPerWeek: map['target_per_week'] as int,
      reminder: minutes == null
          ? null
          : TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
  }
}
