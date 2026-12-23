import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/push_service.dart';
import '../state/auth_state.dart';
import '../state/settings_state.dart';
import 'cloud_status_tile.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsState>();
    final user = context.select((AuthState s) => s.user);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Akun'),
            subtitle: Text(user?.email ?? '-'),
          ),
          if (user != null) CloudStatusTile(uid: user.uid),
          const SizedBox(height: 8),
          DropdownButtonFormField<ThemeMode>(
            initialValue: settings.themeMode,
            decoration: const InputDecoration(labelText: 'Tema'),
            items: const [
              DropdownMenuItem(
                value: ThemeMode.system,
                child: Text('Ikuti sistem'),
              ),
              DropdownMenuItem(value: ThemeMode.light, child: Text('Terang')),
              DropdownMenuItem(value: ThemeMode.dark, child: Text('Gelap')),
            ],
            onChanged: (mode) {
              if (mode == null) return;
              context.read<SettingsState>().setThemeMode(mode);
            },
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Pengingat harian'),
            value: settings.reminderEnabled,
            onChanged: context.read<SettingsState>().setReminderEnabled,
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () async {
              final auth = context.read<AuthState>();
              // Token harus dihapus selagi pengguna masih masuk.
              await context.read<PushService>().stop();
              await auth.signOut();
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
