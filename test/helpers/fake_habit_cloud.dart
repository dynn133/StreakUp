import 'dart:async';

import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/models/habit_log.dart';
import 'package:kebiasaanku/services/habit_cloud.dart';
import 'package:kebiasaanku/utils/date_helper.dart';

/// Server tiruan untuk satu pengguna. Seperti Firestore, saat offline
/// penulisan tidak selesai dan tidak ada kabar yang dipancarkan.
class FakeHabitCloud implements HabitCloud {
  final Map<String, Habit> habits = {};
  final Map<String, HabitLog> logs = {};
  final _changes = StreamController<void>.broadcast();
  bool _online = true;

  bool get online => _online;
  set online(bool value) {
    _online = value;
    if (value) _changes.add(null);
  }

  /// Pendengar terdaftar sejak awal dan kabar ditampung selama pendengar
  /// sibuk, sama seperti snapshots() milik Firestore.
  Stream<List<T>> _watch<T>(Map<String, T> source) {
    late final StreamController<List<T>> controller;
    StreamSubscription<void>? subscription;
    void emit() {
      if (_online) controller.add(source.values.toList());
    }

    controller = StreamController(
      onListen: () {
        subscription = _changes.stream.listen((_) => emit());
        emit();
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  Future<void> _write(void Function() change) {
    if (!_online) return Completer<void>().future;
    change();
    _changes.add(null);
    return Future.value();
  }

  String _logId(HabitLog log) => '${log.habitId}_${dateKey(log.date)}';

  @override
  Stream<List<Habit>> watchHabits(String uid) => _watch(habits);

  @override
  Stream<List<HabitLog>> watchLogs(String uid) => _watch(logs);

  @override
  Future<void> saveHabit(String uid, Habit habit) =>
      _write(() => habits[habit.id] = habit);

  @override
  Future<void> saveLog(String uid, HabitLog log) =>
      _write(() => logs[_logId(log)] = log);

  @override
  Future<void> deleteHabit(String uid, String id, List<HabitLog> old) =>
      _write(() {
        habits.remove(id);
        old.map(_logId).forEach(logs.remove);
      });
}
