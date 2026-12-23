/// Satu pengingat yang berulang setiap hari mulai dari [time].
class Reminder {
  const Reminder({required this.title, required this.time});

  final String title;
  final DateTime time;
}
