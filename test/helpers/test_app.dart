import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kebiasaanku/main.dart';
import 'package:kebiasaanku/models/app_user.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/services/api_service.dart';
import 'package:kebiasaanku/services/cloud_service.dart';
import 'package:kebiasaanku/services/quote_repository.dart';
import 'package:kebiasaanku/services/reminder_service.dart';
import 'package:kebiasaanku/state/account_state.dart';
import 'package:kebiasaanku/state/habit_state.dart';
import 'package:kebiasaanku/state/settings_state.dart';
import 'package:kebiasaanku/storage/database_helper.dart';
import 'package:kebiasaanku/storage/settings_storage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fake_database.dart';
import 'fake_services.dart';

/// Hari yang dipakai semua test: Kamis, 24 Desember 2026.
final thursday = DateTime(2026, 12, 24, 9);

const belajar = Habit(
  id: 'belajar',
  name: 'Belajar 30 menit',
  category: HabitCategory.belajar,
  targetPerWeek: 2,
);

const olahraga = Habit(
  id: 'olahraga',
  name: 'Berolahraga',
  category: HabitCategory.olahraga,
  targetPerWeek: 3,
);

/// State dengan tanggal tetap dan kebiasaan yang diberikan.
Future<HabitState> makeHabits([
  List<Habit> habits = const [belajar, olahraga],
]) => openHabits(FakeDatabase(habits));

/// Membuka data pengguna u1 dari [db] tanpa sinkronisasi.
Future<HabitState> openHabits(DatabaseHelper db, {FakeSync? sync}) async {
  final state = HabitState(db, sync ?? FakeSync(), clock: () => thursday);
  await state.openUser('u1');
  return state;
}

/// Pengaturan yang disimpan di memori, bukan di HP.
SettingsState makeSettings() {
  useMemoryPreferences();
  return SettingsState(SettingsStorage());
}

void useMemoryPreferences() => SharedPreferencesAsyncPlatform.instance =
    InMemorySharedPreferencesAsync.empty();

/// Jawaban server tiruan. Test tidak pernah memakai internet sungguhan.
Future<http.Response> quoteResponse(http.Request request) async =>
    request.method == 'POST'
    ? http.Response(request.body, 201)
    : http.Response('{"id":1,"quote":"Mulai saja","author":"Ani"}', 200);

/// Membuka aplikasi dengan Provider yang sama seperti di main.dart.
Future<void> openApp(
  WidgetTester tester, {
  HabitState? habits,
  AppUser? signedIn,
  ReminderService? reminders,
  FakeCloud? cloud,
  MockClientHandler server = quoteResponse,
}) async {
  final habitState = habits ?? await makeHabits();
  final settings = makeSettings();
  final fakeCloud = cloud ?? FakeCloud();
  final account = AccountState(
    FakeAuth(signedIn),
    fakeCloud,
    FakeMessaging(),
    habitState,
  );
  final api = ApiService(client: MockClient(server));
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: account),
        ChangeNotifierProvider.value(value: habitState),
        ChangeNotifierProvider.value(value: settings),
        Provider<CloudService>.value(value: fakeCloud),
        Provider<ReminderService>(create: (_) => reminders ?? FakeReminders()),
        Provider(create: (_) => QuoteRepository(api, SettingsStorage())),
      ],
      child: const KebiasaanKuApp(),
    ),
  );
  // Menunggu AuthGate selesai memeriksa sesi.
  await tester.pump();
  await tester.pump();
}

/// Membuka aplikasi lalu masuk sampai halaman Beranda.
Future<void> login(
  WidgetTester tester, {
  HabitState? habits,
  ReminderService? reminders,
  FakeCloud? cloud,
  MockClientHandler server = quoteResponse,
}) async {
  await openApp(
    tester,
    habits: habits,
    reminders: reminders,
    cloud: cloud,
    server: server,
  );
  await tester.enterText(find.byType(TextFormField).at(0), 'a@contoh.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'rahasia');
  await tester.ensureVisible(find.text('Masuk'));
  await tester.tap(find.text('Masuk'));
  await tester.pumpAndSettle();
}
