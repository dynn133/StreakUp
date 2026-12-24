import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../services/cloud_service.dart';
import '../services/sync_service.dart';
import '../state/habit_state.dart';

/// Status sinkronisasi dan jumlah kebiasaan di server, diperbarui langsung
/// (realtime) dari Firestore.
class CloudStatusCard extends StatefulWidget {
  const CloudStatusCard({super.key, required this.userId});

  final String userId;

  @override
  State<CloudStatusCard> createState() => _CloudStatusCardState();
}

class _CloudStatusCardState extends State<CloudStatusCard> {
  late Stream<List<Habit>> _cloudHabits;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() =>
      _cloudHabits = context.read<CloudService>().watchHabits(widget.userId);

  void _retry() {
    context.read<HabitState>().retrySync();
    setState(_listen);
  }

  @override
  Widget build(BuildContext context) {
    final habits = context.read<HabitState>();
    final pending = context.select<HabitState, int>(
      (state) => state.pendingCount,
    );
    final waiting = pending == 0
        ? 'Data kamu tetap tersimpan di HP'
        : '$pending perubahan menunggu dikirim';

    return Card(
      child: StreamBuilder<List<Habit>>(
        stream: _cloudHabits,
        builder: (context, snapshot) => ValueListenableBuilder<SyncStatus>(
          valueListenable: habits.syncStatus,
          builder: (context, status, _) {
            // Selama masih ada yang menunggu, belum boleh disebut selesai.
            final current = status == SyncStatus.synced && pending > 0
                ? SyncStatus.syncing
                : status;
            final count = snapshot.data?.length;

            final (icon, title, subtitle) = switch (current) {
              SyncStatus.synced => (
                Icons.cloud_done_outlined,
                count == null
                    ? 'Tersinkronisasi'
                    : '$count kebiasaan tersimpan di server',
                'Semua perubahan sudah terkirim',
              ),
              SyncStatus.syncing => (
                Icons.cloud_sync_outlined,
                'Menyinkronkan...',
                pending == 0
                    ? 'Menghubungkan ke server'
                    : '$pending perubahan sedang dikirim',
              ),
              SyncStatus.offline => (
                Icons.cloud_off_outlined,
                'Sedang offline',
                waiting,
              ),
              SyncStatus.failed => (
                Icons.sync_problem_rounded,
                'Sinkronisasi gagal',
                waiting,
              ),
            };
            final canRetry =
                current == SyncStatus.offline || current == SyncStatus.failed;

            return ListTile(
              leading: Icon(
                icon,
                color: current == SyncStatus.failed
                    ? Theme.of(context).colorScheme.error
                    : null,
              ),
              title: Text(title),
              subtitle: Text(subtitle),
              trailing: canRetry
                  ? IconButton(
                      tooltip: 'Coba lagi',
                      icon: const Icon(Icons.refresh_rounded),
                      onPressed: _retry,
                    )
                  : null,
            );
          },
        ),
      ),
    );
  }
}
