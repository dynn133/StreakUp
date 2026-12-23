import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/login_page.dart';
import 'services/api_service.dart';
import 'services/quote_repository.dart';
import 'state/habit_state.dart';
import 'state/settings_state.dart';
import 'storage/database_helper.dart';
import 'storage/settings_storage.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // Wajib dipanggil sebelum memakai penyimpanan di main().
  WidgetsFlutterBinding.ensureInitialized();

  final habits = HabitState(DatabaseHelper.instance);
  final storage = SettingsStorage();
  final settings = SettingsState(storage);
  final quotes = QuoteRepository(ApiService(), storage);
  // Data dibaca sebelum aplikasi tampil agar tema dan isinya langsung benar.
  await Future.wait([habits.load(), settings.load()]);

  runApp(
    // Provider dipasang paling atas agar bisa dipakai semua halaman.
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: habits),
        ChangeNotifierProvider.value(value: settings),
        // Provider biasa karena repository tidak memakai notifyListeners().
        Provider.value(value: quotes),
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
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // select: hanya dibangun ulang bila pilihan tema berubah.
      themeMode: context.select<SettingsState, ThemeMode>(
        (settings) => settings.themeMode,
      ),
      home: const LoginPage(),
    );
  }
}
