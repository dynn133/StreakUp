import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/account_state.dart';
import '../state/settings_state.dart';
import '../widgets/about_card.dart';
import '../widgets/cloud_status_card.dart';
import '../widgets/page_body.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_stats.dart';
import '../widgets/reminder_tile.dart';

/// Data akun, statistik, status sinkronisasi, dan pengaturan.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  /// Menampilkan dialog dulu agar pengguna tidak keluar tanpa sengaja.
  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari aplikasi?'),
        content: const Text('Kamu akan kembali ke halaman masuk.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (shouldLogout != true || !context.mounted) return;
    // AuthGate otomatis kembali ke halaman masuk.
    await context.read<AccountState>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final account = context.watch<AccountState>();
    final user = account.user;
    // Sesaat setelah keluar, halaman ini masih digambar tanpa pengguna.
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: PageBody(
        children: [
          ProfileHeader(user: user, profile: account.profile),
          const SizedBox(height: 20),
          const ProfileStats(),
          const SizedBox(height: 12),
          CloudStatusCard(userId: user.id),
          const SizedBox(height: 28),
          Text('Tema', style: text.titleMedium),
          const SizedBox(height: 12),
          // Consumer: hanya tombol pilihan tema yang membaca SettingsState.
          Consumer<SettingsState>(
            builder: (context, settings, child) => SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('Sistem')),
                ButtonSegment(value: ThemeMode.light, label: Text('Terang')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Gelap')),
              ],
              selected: {settings.themeMode},
              // read: dipakai di dalam aksi tombol, bukan untuk tampilan.
              onSelectionChanged: (choice) =>
                  context.read<SettingsState>().setThemeMode(choice.first),
            ),
          ),
          const SizedBox(height: 16),
          const ReminderTile(),
          const SizedBox(height: 20),
          Text('Tentang aplikasi', style: text.titleMedium),
          const SizedBox(height: 12),
          const AboutCard(),
          const SizedBox(height: 28),
          FilledButton.tonalIcon(
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
