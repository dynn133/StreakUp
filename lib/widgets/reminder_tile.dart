import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/reminder_service.dart';
import '../state/habit_state.dart';
import '../state/settings_state.dart';

/// Tombol pengingat. Hanya terlihat menyala bila Android juga mengizinkan
/// notifikasi, sehingga tidak menjanjikan pengingat yang tidak akan muncul.
class ReminderTile extends StatefulWidget {
  const ReminderTile({super.key});

  @override
  State<ReminderTile> createState() => _ReminderTileState();
}

class _ReminderTileState extends State<ReminderTile> {
  late final AppLifecycleListener _lifecycle;
  bool _allowed = true;

  @override
  void initState() {
    super.initState();
    _checkPermission();
    // Izin bisa saja diubah lewat pengaturan HP, lalu kembali ke sini.
    _lifecycle = AppLifecycleListener(onResume: _checkPermission);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _checkPermission() async {
    final allowed = await context.read<ReminderService>().isAllowed();
    if (mounted) setState(() => _allowed = allowed);
  }

  Future<void> _change(bool on) async {
    final settings = context.read<SettingsState>();
    final messenger = ScaffoldMessenger.of(context);
    if (on && !_allowed) {
      final allowed = await context.read<ReminderService>().requestPermission();
      if (mounted) setState(() => _allowed = allowed);
      if (!allowed) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Izinkan notifikasi lewat pengaturan HP dulu.'),
          ),
        );
        return;
      }
    }
    // main.dart menjadwalkan atau menghapus pengingat setelah nilai ini berubah.
    settings.setReminderOn(on);
  }

  String _description(bool on, int count) {
    if (!_allowed) return 'Izin notifikasi belum diberikan';
    if (!on) return 'Semua pengingat dimatikan';
    if (count == 0) return 'Belum ada kebiasaan yang memakai jam pengingat';
    return '$count kebiasaan diingatkan sesuai jamnya';
  }

  @override
  Widget build(BuildContext context) {
    final on = context.select<SettingsState, bool>(
      (settings) => settings.reminderOn,
    );
    final count = context.select<HabitState, int>(
      (state) => state.reminders.length,
    );

    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Pengingat'),
      subtitle: Text(_description(on, count)),
      value: on && _allowed,
      onChanged: _change,
    );
  }
}
