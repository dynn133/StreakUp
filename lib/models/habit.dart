/// Kebiasaan yang ingin dibangun pengguna.
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.targetPerWeek,
    this.reminderMinutes,
  });

  final String id;
  final String name;

  /// Target jumlah hari per minggu (1 sampai 7).
  final int targetPerWeek;

  /// Jam pengingat dalam menit sejak tengah malam; null berarti tanpa
  /// pengingat. Contoh: 06.30 disimpan sebagai 390.
  final int? reminderMinutes;

  String get reminderLabel {
    final m = reminderMinutes;
    if (m == null) return 'Tanpa pengingat';
    final jam = (m ~/ 60).toString().padLeft(2, '0');
    final menit = (m % 60).toString().padLeft(2, '0');
    return '$jam.$menit';
  }

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
    id: json['id'] as String,
    name: json['name'] as String,
    targetPerWeek: json['targetPerWeek'] as int,
    reminderMinutes: json['reminderMinutes'] as int?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'targetPerWeek': targetPerWeek,
    'reminderMinutes': reminderMinutes,
  };
}
