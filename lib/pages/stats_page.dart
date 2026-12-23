import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/habit_state.dart';
import 'empty_habits.dart';

/// Statistik mingguan: capaian tiap kebiasaan terhadap targetnya.
class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistik minggu ini')),
      body: Consumer<HabitState>(
        builder: (context, state, _) {
          if (state.habits.isEmpty) {
            return const SingleChildScrollView(
              child: Center(child: EmptyHabits()),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final habit in state.habits)
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${state.doneThisWeek(habit.id)} dari '
                        '${habit.targetPerWeek} hari, '
                        'beruntun ${state.streak(habit.id)} hari',
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value:
                            (state.doneThisWeek(habit.id) / habit.targetPerWeek)
                                .clamp(0.0, 1.0),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
