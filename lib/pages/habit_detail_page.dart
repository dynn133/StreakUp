import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../state/habit_state.dart';
import '../utils/date_helper.dart';
import 'habit_form_page.dart';

class HabitDetailPage extends StatelessWidget {
  const HabitDetailPage({super.key, required this.habit});

  final Habit habit;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus kebiasaan?'),
        content: const Text('Riwayat centangnya juga akan terhapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<HabitState>().deleteHabit(habit.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HabitState>();
    // Ambil versi terbaru karena data bisa berubah setelah halaman Edit.
    final current = state.findById(habit.id) ?? habit;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail kebiasaan'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => HabitFormPage(habit: current),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(current.name, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          _InfoRow('Pengingat', current.reminderLabel),
          _InfoRow('Beruntun', '${state.streak(current.id)} hari'),
          _InfoRow(
            'Minggu ini',
            '${state.doneThisWeek(current.id)} dari '
                '${current.targetPerWeek} hari',
          ),
          const SizedBox(height: 16),
          Text(
            '7 hari terakhir',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (var i = 0; i < 7; i++)
            _dayTile(context, current, addDays(state.today, -i)),
        ],
      ),
    );
  }

  Widget _dayTile(BuildContext context, Habit current, DateTime day) {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(longDate(day)),
      value: context.read<HabitState>().isDone(current.id, day),
      onChanged: (_) => context.read<HabitState>().toggle(current.id, day),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }
}
