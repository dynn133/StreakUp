import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/state/habit_state.dart';

import '../helpers/fake_database.dart';
import '../helpers/test_app.dart';

void main() {
  late HabitState state;
  final today = DateTime(2026, 12, 24);
  final monday = DateTime(2026, 12, 21);

  setUp(() async => state = await makeHabits());

  test('add menambah kebiasaan dan memberi tahu tampilan', () async {
    state = await makeHabits([]);
    var notified = 0;
    state.addListener(() => notified++);
    await state.add(belajar);

    expect(state.habits.single.name, 'Belajar 30 menit');
    expect(notified, 1);
  });

  test('update mengubah data tanpa menghilangkan centang', () async {
    await state.toggle('belajar', today);
    await state.update(
      const Habit(
        id: 'belajar',
        name: 'Belajar 1 jam',
        category: HabitCategory.belajar,
        targetPerWeek: 5,
      ),
    );
    expect(state.findById('belajar')?.name, 'Belajar 1 jam');
    expect(state.isDone('belajar', today), isTrue);
  });

  test('delete menghapus kebiasaan dan centangnya', () async {
    await state.toggle('belajar', today);
    await state.delete('belajar');

    expect(state.findById('belajar'), isNull);
    expect(state.isDone('belajar', today), isFalse);
    expect(state.doneOn(today), 0);
  });

  test('toggle mencentang lalu membatalkan', () async {
    await state.toggle('belajar', thursday);
    expect(state.doneOn(today), 1);
    await state.toggle('belajar', thursday);
    expect(state.doneOn(today), 0);
  });

  test('hari yang belum tiba tidak bisa dicentang', () async {
    final friday = DateTime(2026, 12, 25);
    await state.toggle('belajar', friday);
    expect(state.isDone('belajar', friday), isFalse);
  });

  test('doneThisWeek tidak menghitung minggu lalu', () async {
    await state.toggle('belajar', monday);
    await state.toggle('belajar', DateTime(2026, 12, 20));
    expect(state.doneThisWeek('belajar'), 1);
  });

  test(
    'totalDone dan bestStreak tidak menghitung yang sudah dihapus',
    () async {
      for (final day in [20, 21, 22]) {
        await state.toggle('belajar', DateTime(2026, 12, day));
      }
      await state.toggle('olahraga', today);
      expect(state.totalDone, 4);
      expect(state.bestStreak, 3);

      await state.delete('belajar');
      expect(state.totalDone, 1);
      expect(state.bestStreak, 1);
    },
  );

  test('daftar kebiasaan tidak bisa diubah langsung dari luar', () {
    expect(() => state.habits.clear(), throwsUnsupportedError);
  });

  test('tampilan tidak berubah bila database gagal menulis', () async {
    final db = FakeDatabase([belajar]);
    state = await openHabits(db);
    db.failWrites = true;

    await expectLater(state.toggle('belajar', today), throwsException);
    await expectLater(state.delete('belajar'), throwsException);
    expect(state.isDone('belajar', today), isFalse);
    expect(state.habits, hasLength(1));
  });
}
