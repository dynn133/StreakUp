import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/services/habit_sync.dart';
import 'package:kebiasaanku/state/habit_state.dart';

import '../helpers/fake_api.dart';
import '../helpers/fake_habit_cloud.dart';
import '../helpers/fake_habit_storage.dart';

void main() {
  // Rabu, 23 Desember 2026.
  final today = DateTime(2026, 12, 23);
  late FakeServer server;
  late FakeHabitStorage storage;
  late HabitState state;
  late String id;

  Future<HabitState> open(String user) async {
    final state = HabitState(
      storage,
      server.api,
      HabitSync(storage, FakeHabitCloud()),
      now: () => DateTime(2026, 12, 23, 9),
    )..setUser(user);
    await pumpEventQueue();
    return state;
  }

  setUp(() async {
    server = FakeServer();
    storage = FakeHabitStorage();
    state = await open('a@contoh.com');
    await state.addHabit(name: 'Olahraga', targetPerWeek: 3);
    id = state.habits.single.id;
  });

  test('toggle mencentang lalu membatalkan', () {
    state.toggle(id, today);
    expect(state.isDone(id, today), isTrue);
    state.toggle(id, today);
    expect(state.isDone(id, today), isFalse);
  });

  test('streak menghitung hari berturut-turut dan berhenti saat bolong', () {
    for (final day in [23, 22, 21, 19]) {
      state.toggle(id, DateTime(2026, 12, day));
    }
    expect(state.streak(id), 3);
  });

  test('streak tidak putus saat hari ini belum dicentang', () {
    state.toggle(id, DateTime(2026, 12, 22));
    state.toggle(id, DateTime(2026, 12, 21));
    expect(state.streak(id), 2);
  });

  test('doneThisWeek hanya menghitung sejak Senin', () {
    // 20 Desember 2026 adalah Minggu pada pekan sebelumnya.
    for (final day in [20, 21, 23]) {
      state.toggle(id, DateTime(2026, 12, day));
    }
    expect(state.doneThisWeek(id), 2);
  });

  test('deleteHabit menghapus kebiasaan dan riwayatnya', () {
    state.toggle(id, today);
    state.deleteHabit(id);
    expect(state.habits, isEmpty);
    expect(state.isDone(id, today), isFalse);
  });

  test('data dikosongkan saat akun berganti', () {
    state.setUser('b@contoh.com');
    expect(state.habits, isEmpty);
  });

  test('data tetap ada setelah aplikasi dibuka ulang', () async {
    await state.toggle(id, today);
    final reopened = await open('a@contoh.com');
    expect(reopened.habits.single.name, 'Olahraga');
    expect(reopened.isDone(id, today), isTrue);
    expect((await open('b@contoh.com')).habits, isEmpty);
  });

  test('kebiasaan offline masuk antrean lalu terkirim saat online', () async {
    expect(server.postCount, 1);
    server.online = false;
    await state.addHabit(name: 'Tidur', targetPerWeek: 7);
    expect(state.habits, hasLength(2));
    expect(state.pendingCount, 1);

    server.online = true;
    final reopened = await open('a@contoh.com');
    expect(reopened.pendingCount, 0);
    expect(server.postCount, 2);
  });

  test('gagal menyimpan mengembalikan data dan memberi pesan', () async {
    storage.fail = true;
    await state.toggle(id, today);
    expect(state.isDone(id, today), isFalse);
    expect(state.error, isNotNull);
  });
}
