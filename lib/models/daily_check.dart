/// Catatan harian: satu kebiasaan pada satu tanggal, selesai atau belum.
class DailyCheck {
  const DailyCheck({
    required this.habitId,
    required this.date,
    required this.done,
  });

  final String habitId;
  final DateTime date;
  final bool done;

  /// SQLite tidak punya tipe tanggal dan bool, jadi tanggal disimpan sebagai
  /// teks (2026-12-24) dan bool sebagai angka 1 atau 0.
  Map<String, Object?> toMap() => {
    'habit_id': habitId,
    'date': date.toIso8601String().substring(0, 10),
    'done': done ? 1 : 0,
  };

  factory DailyCheck.fromMap(Map<String, Object?> map) => DailyCheck(
    habitId: map['habit_id'] as String,
    date: DateTime.parse(map['date'] as String),
    done: map['done'] == 1,
  );
}
