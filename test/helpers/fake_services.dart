import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:kebiasaanku/models/app_user.dart';
import 'package:kebiasaanku/models/daily_check.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/services/auth_service.dart';
import 'package:kebiasaanku/services/cloud_service.dart';
import 'package:kebiasaanku/services/messaging_service.dart';
import 'package:kebiasaanku/services/sync_service.dart';

/// Pengganti Firebase Authentication. Kata sandi yang benar: rahasia.
class FakeAuth implements AuthService {
  FakeAuth([AppUser? signedIn]) {
    _changes.add(signedIn);
  }

  final _changes = StreamController<AppUser?>();

  @override
  Stream<AppUser?> get userChanges => _changes.stream;

  @override
  Future<void> login(String email, String password) async {
    if (password != 'rahasia') {
      throw AuthException(AuthService.messageFor('invalid-credential'));
    }
    _changes.add(AppUser(id: 'u1', name: 'Udin', email: email));
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (email == 'ada@contoh.com') {
      throw AuthException(AuthService.messageFor('email-already-in-use'));
    }
    _changes.add(AppUser(id: 'u1', name: name, email: email));
  }

  @override
  Future<void> logout() async => _changes.add(null);
}

/// Pengganti Firestore yang bisa dibuat offline.
class FakeCloud implements CloudService {
  bool online = true;
  final Map<String, Habit> habits = {};
  final Map<String, DailyCheck> checks = {};
  final _changes = StreamController<void>.broadcast();

  void _requireOnline() {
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

/// Untuk test yang tidak membahas sinkronisasi.
class FakeSync implements SyncService {
  @override
  Duration get timeout => Duration.zero;

  @override
  void start(String userId, {required Future<void> Function() onChanged}) {}

  @override
  void stop() {}

  @override
  Future<void> push() async {}
}
