import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../services/habit_cloud.dart';

/// Jumlah kebiasaan yang tersimpan di Firestore, diperbarui secara realtime.
class CloudStatusTile extends StatefulWidget {
  const CloudStatusTile({super.key, required this.uid});

  final String uid;

  @override
  State<CloudStatusTile> createState() => _CloudStatusTileState();
}

class _CloudStatusTileState extends State<CloudStatusTile> {
  late final Stream<List<Habit>> _habits = context
      .read<HabitCloud>()
      .watchHabits(widget.uid);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Habit>>(
      stream: _habits,
      builder: (context, snapshot) {
        final habits = snapshot.data;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Tersimpan di cloud'),
          subtitle: Text(
            snapshot.hasError
                ? 'Data cloud tidak dapat dibaca'
                : habits == null
                ? 'Menunggu koneksi'
                : '${habits.length} kebiasaan',
          ),
        );
      },
    );
  }
}
