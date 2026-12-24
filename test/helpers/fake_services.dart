import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:kebiasaanku/models/app_user.dart';
import 'package:kebiasaanku/models/daily_check.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/models/reminder.dart';
import 'package:kebiasaanku/models/user_profile.dart';
import 'package:kebiasaanku/services/auth_service.dart';
import 'package:kebiasaanku/services/cloud_service.dart';
import 'package:kebiasaanku/services/messaging_service.dart';
import 'package:kebiasaanku/services/reminder_service.dart';
import 'package:kebiasaanku/services/sync_service.dart';

/// Pengganti Firebase Authentication. Kata sandi yang benar: rahasia.
class FakeAuth implements AuthService {
  FakeAuth([AppUser? signedIn]) {
    _send(signedIn);
  }

  final _changes = StreamController<AppUser?>();
  AppUser? _user;

  void _send(AppUser? user) {
    _user = user;
    _changes.add(user);
  }

  @override
  Stream<AppUser?> get userChanges => _changes.stream;

  @override
  Future<void> login(String email, String password) async {
    if (password != 'rahasia') {
      throw AuthException(AuthService.messageFor('invalid-credential'));
    }
    _send(AppUser(id: 'u1', name: 'Udin', email: email));
  }

  @override
  Future<String> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (email == 'ada@contoh.com') {
      throw AuthException(AuthService.messageFor('email-already-in-use'));
    }
    _send(AppUser(id: 'u1', name: name, email: email));
    return 'u1';
  }

  @override
  Future<void> logout() async => _send(null);

  /// Nama "Tanpa Internet" dipakai untuk mencoba kegagalan.
  @override
  Future<void> updateName(String name) async {
    if (name == 'Tanpa Internet') {
      throw AuthException(AuthService.messageFor('network-request-failed'));
    }
    _send(AppUser(id: _user!.id, name: name, email: _user!.email));
  }
}

/// Pengganti Firestore yang bisa dibuat offline.
class FakeCloud implements CloudService {
  bool online = true;

  /// Bila true, server menolak semua tulisan walaupun internet ada.
  bool rejectWrites = false;
  final Map<String, Habit> habits = {};
  final Map<String, DailyCheck> checks = {};
  UserProfile? profile;
  final _changes = StreamController<void>.broadcast();

  void _requireOnline() {
    if (rejectWrites) throw Exception('ditolak server');
    if (!online) throw http.ClientException('offline');
  }

  /// Memberi kabar kepada semua yang mendengarkan, seperti server asli.
  void notify() => _changes.add(null);

  Stream<T> _watch<T>(T Function() read) async* {
    if (online) yield read();
    await for (final _ in _changes.stream) {
      if (online) yield read();
    }
  }

  @override
  Stream<UserProfile?> watchProfile(String userId) async* {
    yield profile;
    yield* _changes.stream.map((_) => profile);
  }

  @override
  Future<void> saveProfile(String userId, UserProfile value) async {
    _requireOnline();
    profile = value;
    notify();
  }

  @override
  Stream<bool> watchOnline(String userId) async* {
    yield online;
    yield* _changes.stream.map((_) => online);
  }

  @override
  Stream<List<Habit>> watchHabits(String userId) =>
      _watch(() => habits.values.toList());

  @override
  Stream<List<DailyCheck>> watchChecks(String userId) =>
      _watch(() => checks.values.toList());

  @override
  Future<void> saveHabit(String userId, Habit habit) async {
    _requireOnline();
    habits[habit.id] = habit;
    notify();
  }

  @override
  Future<void> saveCheck(String userId, DailyCheck check) async {
    _requireOnline();
    checks['${check.habitId} ${check.date}'] = check;
    notify();
  }

  @override
  Future<void> deleteHabit(String userId, String habitId) async {
    _requireOnline();
    habits.remove(habitId);
    checks.removeWhere((_, check) => check.habitId == habitId);
    notify();
  }

  @override
  Future<void> saveToken(String userId, String? token) async {}
}

class FakeMessaging implements MessagingService {
  @override
  Stream<String> get foregroundMessages => const Stream.empty();

  @override
  Future<void> start(String userId) async {}

  @override
  Future<void> stop() async {}
}

/// Izin notifikasi tiruan. [grants] adalah jawaban saat izin diminta.
class FakeReminders implements ReminderService {
  FakeReminders({this.allowed = true, this.grants = true});

  bool allowed;
  final bool grants;

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> requestPermission() async => allowed = grants;

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {}
}

/// Untuk test yang tidak membahas sinkronisasi. Statusnya bisa diatur.
class FakeSync implements SyncService {
  @override
  final ValueNotifier<SyncStatus> status = ValueNotifier(SyncStatus.synced);

  /// Berapa kali sinkronisasi dimulai.
  int starts = 0;

  @override
  Duration get timeout => Duration.zero;

  @override
  void start(String userId, {required Future<void> Function() onChanged}) =>
      starts++;

  @override
  void stop() {}

  @override
  Future<void> push() async {}
}
