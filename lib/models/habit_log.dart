import '../utils/date_helper.dart';

/// Catatan harian: apakah sebuah kebiasaan selesai pada tanggal tertentu.
class HabitLog {
  HabitLog({required this.habitId, required DateTime date, required this.done})
    : date = dateOnly(date);

  final String habitId;
  final DateTime date;
  final bool done;

  factory HabitLog.fromJson(Map<String, dynamic> json) => HabitLog(
    habitId: json['habitId'] as String,
    date: DateTime.parse(json['date'] as String),
    done: json['done'] as bool,
  );

  Map<String, dynamic> toJson() => {
    'habitId': habitId,
    'date': dateKey(date),
    'done': done,
  };
}
