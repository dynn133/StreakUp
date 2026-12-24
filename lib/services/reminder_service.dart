import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as timezones;
import 'package:timezone/timezone.dart' as tz;

import '../models/reminder.dart';

/// Menjadwalkan pengingat di HP. Tetap muncul saat offline dan saat aplikasi
/// ditutup karena alarmnya dipegang oleh Android.
class ReminderService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  Future<void> _queue = Future.value();

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'pengingat',
      'Pengingat kebiasaan',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Apakah Android mengizinkan aplikasi ini menampilkan notifikasi.
  Future<bool> isAllowed() async =>
      await _android?.areNotificationsEnabled() ?? false;

  /// Meminta izin notifikasi. Hasilnya false bila pengguna menolak.
  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? false;

  /// Mengganti semua jadwal lama dengan [reminders].
  /// Dikerjakan bergantian agar dua perubahan cepat tidak saling menimpa.
  Future<void> replaceAll(List<Reminder> reminders) => _queue = _queue
      .then((_) => _replaceAll(reminders))
      .catchError((Object e) => debugPrint('Pengingat gagal dijadwalkan: $e'));

  Future<void> _replaceAll(List<Reminder> reminders) async {
    if (!_ready) {
      timezones.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
        ),
      );
      _ready = true;
    }

    await _plugin.cancelAllPendingNotifications();
    if (reminders.isEmpty) return;

    final zone = await FlutterTimezone.getLocalTimezone();
    final location = tz.getLocation(zone.identifier);
    final exact = await _android?.canScheduleExactNotifications();

    var id = 0;
    for (final reminder in reminders) {
      for (final (:time, :repeat) in reminder.times) {
        await _plugin.zonedSchedule(
          id: id++,
          title: reminder.title,
          body: 'Waktunya menjalankan kebiasaanmu.',
          scheduledDate: tz.TZDateTime(
            location,
            time.year,
            time.month,
            time.day,
            time.hour,
            time.minute,
          ),
          notificationDetails: _details,
          androidScheduleMode: exact ?? false
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
          // Bila diulang, plugin hanya memakai jam (dan harinya), bukan
          // tanggalnya. Lihat reminderTimes().
          matchDateTimeComponents: switch (repeat) {
            ReminderRepeat.once => null,
            ReminderRepeat.daily => DateTimeComponents.time,
            ReminderRepeat.weekly => DateTimeComponents.dayOfWeekAndTime,
          },
        );
      }
    }
  }
}
