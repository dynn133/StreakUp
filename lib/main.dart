import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_gate.dart';
import 'firebase_options.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/cloud_service.dart';
import 'services/messaging_service.dart';
import 'services/quote_repository.dart';
import 'services/reminder_service.dart';
import 'services/sync_service.dart';
import 'state/account_state.dart';
import 'state/habit_state.dart';
import 'state/settings_state.dart';
import 'storage/database_helper.dart';
import 'storage/settings_storage.dart';
import 'theme/app_theme.dart';

/// Dipakai untuk menampilkan pesan FCM dari luar halaman.
final _messengerKey = GlobalKey<ScaffoldMessengerState>();

/// Bernilai true hanya bila dijalankan dengan
/// --dart-define=USE_EMULATOR=true, supaya tes tidak menyentuh data asli.
const _useEmulator = bool.fromEnvironment('USE_EMULATOR');

Future<void> main() async {
  // Wajib dipanggil sebelum memakai Firebase dan penyimpanan di main().
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (_useEmulator) {
    // Alamat laptop dibuat terlihat dari HP lewat perintah adb reverse.
    await FirebaseAuth.instance.useAuthEmulator(
      'localhost',
      9099,
      automaticHostMapping: false,
    );
    FirebaseFirestore.instance.useFirestoreEmulator(
      'localhost',
      8080,
      automaticHostMapping: false,
    );
  }

  // Pengaturan dibaca sebelum aplikasi tampil agar temanya langsung benar.
  final storage = SettingsStorage();
  final settings = SettingsState(storage);
  await settings.load();

  final database = DatabaseHelper.instance;
  final cloud = CloudService();
  final messaging = MessagingService(cloud);
  final habits = HabitState(database, SyncService(database, cloud));
  final account = AccountState(AuthService(), cloud, messaging, habits);

  // Pengingat dijadwalkan ulang setiap kali kebiasaan atau pengaturan berubah.
  final reminders = ReminderService();
  void updateReminders() =>
      reminders.replaceAll(settings.reminderOn ? habits.reminders : const []);
  habits.addListener(updateReminders);
  settings.addListener(updateReminders);

  messaging.foregroundMessages.listen(
    (message) => _messengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message)),
    ),
  );

  runApp(
    // Provider dipasang paling atas agar bisa dipakai semua halaman.
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: account),
        ChangeNotifierProvider.value(value: habits),
        ChangeNotifierProvider.value(value: settings),
        // Provider biasa karena ketiganya tidak memakai notifyListeners().
        Provider.value(value: cloud),
        Provider.value(value: reminders),
        Provider(create: (_) => QuoteRepository(ApiService(), storage)),
      ],
      child: const KebiasaanKuApp(),
    ),
  );
}

class KebiasaanKuApp extends StatelessWidget {
  const KebiasaanKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KebiasaanKu',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // select: hanya dibangun ulang bila pilihan tema berubah.
      themeMode: context.select<SettingsState, ThemeMode>(
        (settings) => settings.themeMode,
      ),
      home: const AuthGate(),
    );
  }
}
