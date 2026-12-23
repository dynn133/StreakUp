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
    final exact = await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.canScheduleExactNotifications();

    for (final (index, reminder) in reminders.indexed) {
      final time = reminder.time;
      await _plugin.zonedSchedule(
        id: index,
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
        // Diulang setiap hari pada jam yang sama.
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }
}
