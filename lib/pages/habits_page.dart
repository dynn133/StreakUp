import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/habit_state.dart';
import 'empty_habits.dart';
import 'habit_detail_page.dart';
import 'habit_form_page.dart';

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HabitState>();
    final habits = state.habits;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kebiasaan'),
        actions: [
          IconButton(
            tooltip: 'Tambah kebiasaan',
            icon: const Icon(Icons.add),
            onPressed: state.loading
                ? null
                : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const HabitFormPage(),
                    ),
                  ),
          ),
        ],
      ),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : habits.isEmpty
          ? const SingleChildScrollView(child: Center(child: EmptyHabits()))
          : ListView.builder(
              itemCount: habits.length,
              itemBuilder: (context, index) {
                final habit = habits[index];
                return ListTile(
                  title: Text(habit.name),
                  subtitle: Text(
                    '${habit.targetPerWeek} hari per minggu, '
                    '${habit.reminderLabel}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  // Passing data berupa object model Habit.
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => HabitDetailPage(habit: habit),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
