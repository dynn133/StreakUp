import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../services/cloud_service.dart';
import '../state/habit_state.dart';

/// Status data di server, diperbarui langsung (realtime) dari Firestore.
class CloudStatusCard extends StatefulWidget {
  const CloudStatusCard({super.key, required this.userId});

  final String userId;

  @override
  State<CloudStatusCard> createState() => _CloudStatusCardState();
}

class _CloudStatusCardState extends State<CloudStatusCard> {
  late final Stream<List<Habit>> _cloudHabits;

  @override
  void initState() {
    super.initState();
    _cloudHabits = context.read<CloudService>().watchHabits(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    final pending = context.select<HabitState, int>(
      (state) => state.pendingCount,
    );

    return Card(
      child: StreamBuilder<List<Habit>>(
        stream: _cloudHabits,
        builder: (context, snapshot) {
          final title = switch (snapshot) {
            AsyncSnapshot(hasError: true) => 'Server tidak bisa dibaca',
            AsyncSnapshot(:final data?) =>
              '${data.length} kebiasaan tersimpan di server',
            _ => 'Menghubungkan ke server...',
          };
          return ListTile(
            leading: Icon(
              pending == 0 && snapshot.hasData
                  ? Icons.cloud_done_outlined
                  : Icons.cloud_upload_outlined,
            ),
            title: Text(title),
            subtitle: Text(
              pending == 0
                  ? 'Semua perubahan sudah terkirim'
                  : '$pending perubahan menunggu dikirim',
            ),
          );
        },
      ),
    );
  }
}
