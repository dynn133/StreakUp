/// Cara Android mengulang satu jadwal pengingat.
enum ReminderRepeat { once, daily, weekly }

/// Satu jadwal pengingat: kapan pertama kali muncul dan pengulangannya.
typedef ReminderTime = ({DateTime time, ReminderRepeat repeat});

/// Pengingat untuk satu kebiasaan.
class Reminder {
  const Reminder({required this.title, required this.times});

  final String title;
  final List<ReminderTime> times;
}
