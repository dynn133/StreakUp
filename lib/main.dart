import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_gate.dart';
import 'firebase_options.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/firebase_push_service.dart';
import 'services/firestore_habit_cloud.dart';
import 'services/habit_cloud.dart';
import 'services/habit_sync.dart';
import 'services/push_service.dart';
import 'services/quote_repository.dart';
import 'state/auth_state.dart';
import 'state/habit_state.dart';
import 'state/settings_state.dart';
import 'storage/habit_database.dart';
import 'storage/habit_storage.dart';
import 'storage/preferences_storage.dart';

/// Aktif hanya bila dijalankan dengan --dart-define=USE_EMULATOR=true, agar
/// pengujian memakai Firebase Emulator dan bukan data asli.
const _useEmulator = bool.fromEnvironment('USE_EMULATOR');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (_useEmulator) {
    // 10.0.2.2 adalah alamat komputer dilihat dari emulator Android.
    await FirebaseAuth.instance.useAuthEmulator('10.0.2.2', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('10.0.2.2', 8080);
  }
  runApp(
    KebiasaanKuApp(
      authService: FirebaseAuthService(),
      apiService: ApiService(),
      habitStorage: HabitDatabase(),
      habitCloud: FirestoreHabitCloud(),
      pushService: FirebasePushService(),
      preferences: await PreferencesStorage.open(),
    ),
  );
}

/// Semua layanan diterima dari luar agar dapat diganti dengan fake pada test.
class KebiasaanKuApp extends StatelessWidget {
  const KebiasaanKuApp({
    super.key,
    required this.authService,
    required this.apiService,
    required this.habitStorage,
    required this.habitCloud,
    required this.pushService,
    required this.preferences,
  });

  final AuthService authService;
  final ApiService apiService;
  final HabitStorage habitStorage;
  final HabitCloud habitCloud;
  final PushService pushService;
  final PreferencesStorage preferences;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => QuoteRepository(apiService, preferences)),
        Provider.value(value: habitCloud),
        Provider.value(value: pushService),
        ChangeNotifierProvider(create: (_) => AuthState(authService)),
        ChangeNotifierProvider(create: (_) => SettingsState(preferences)),
        // Data kebiasaan mengikuti akun yang sedang masuk.
        ChangeNotifierProxyProvider<AuthState, HabitState>(
          create: (_) => HabitState(
            habitStorage,
            apiService,
            HabitSync(habitStorage, habitCloud),
          ),
          update: (_, auth, habits) => habits!..setUser(auth.user?.uid),
        ),
      ],
      child: Builder(
        builder: (context) => MaterialApp(
          title: 'KebiasaanKu',
          debugShowCheckedModeBanner: false,
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          themeMode: context.select((SettingsState s) => s.themeMode),
          home: const AuthGate(),
        ),
      ),
    );
  }

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF00796B),
      brightness: brightness,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}
