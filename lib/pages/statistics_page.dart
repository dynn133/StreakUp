import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../state/habit_state.dart';
import '../utils/habit_stats.dart';
import '../widgets/number_card.dart';
import '../widgets/page_body.dart';
import '../widgets/week_chart.dart';

/// Statistik minggu ini, dari Senin sampai Minggu.
class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HabitState>();
    final habits = state.habits;
    final text = Theme.of(context).textTheme;

    if (habits.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Statistik')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Statistik muncul setelah kamu menambah kebiasaan.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final days = weekOf(state.today);
    final values = [for (final day in days) state.doneOn(day)];
    final total = values.fold(0, (sum, value) => sum + value);
    final reached = habits
        .where((habit) => state.doneThisWeek(habit.id) >= habit.targetPerWeek)
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik')),
      body: PageBody(
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: NumberCard(value: '$total', label: 'Centang minggu ini'),
              ),
              Expanded(
                child: NumberCard(
                  value: '$reached/${habits.length}',
                  label: 'Target tercapai',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Selesai per hari', style: text.titleMedium),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
              child: WeekChart(
                days: days,
                values: values,
                maxValue: habits.length,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Target per kebiasaan', style: text.titleMedium),
          const SizedBox(height: 12),
          for (final habit in habits)
            _TargetProgress(habit: habit, done: state.doneThisWeek(habit.id)),
        ],
      ),
    );
  }
}

class _TargetProgress extends StatelessWidget {
  const _TargetProgress({required this.habit, required this.done});

  final Habit habit;
  final int done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(child: Text(habit.name)),
              const SizedBox(width: 12),
              Text('$done/${habit.targetPerWeek} hari'),
            ],
          ),
          LinearProgressIndicator(
            // Dibatasi 1 bila centang melebihi target.
            value: (done / habit.targetPerWeek).clamp(0.0, 1.0),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }
}
