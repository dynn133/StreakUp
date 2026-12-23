import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/habit_state.dart';
import '../utils/date_helper.dart';
import 'empty_habits.dart';
import 'quote_card.dart';

/// Beranda: kutipan dan daftar centang untuk hari ini.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HabitState>();
    final textTheme = Theme.of(context).textTheme;
    final error = state.error;

    return Scaffold(
      appBar: AppBar(title: const Text('Hari ini')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(longDate(state.today), style: textTheme.titleMedium),
          const SizedBox(height: 16),
          const QuoteCard(),
          const SizedBox(height: 16),
          if (error != null)
            Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (state.pendingCount > 0) _PendingRow(state: state),
          if (state.loading)
            const Center(child: CircularProgressIndicator())
          else if (state.habits.isEmpty)
            const EmptyHabits()
          else
            ..._checklist(context, state),
        ],
      ),
    );
  }

  List<Widget> _checklist(BuildContext context, HabitState state) {
    final today = state.today;
    final done = state.doneCountOn(today);
    final total = state.habits.length;
    return [
      Text(
        '$done dari $total selesai',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 8),
      LinearProgressIndicator(value: done / total),
      const SizedBox(height: 8),
      for (final habit in state.habits)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: state.isDone(habit.id, today),
          title: Text(habit.name),
          subtitle: Text('Beruntun ${state.streak(habit.id)} hari'),
          onChanged: (_) => context.read<HabitState>().toggle(habit.id, today),
        ),
    ];
  }
}

/// Pemberitahuan kebiasaan yang belum terkirim ke API.
class _PendingRow extends StatelessWidget {
  const _PendingRow({required this.state});

  final HabitState state;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            state.sending
                ? 'Mengirim kebiasaan...'
                : '${state.pendingCount} kebiasaan belum terkirim',
          ),
        ),
        TextButton(
          onPressed: state.sending
              ? null
              : context.read<HabitState>().sendPending,
          child: const Text('Kirim ulang'),
        ),
      ],
    );
  }
}
