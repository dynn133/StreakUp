import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../pages/habit_form_page.dart';
import 'habit_card.dart';

/// Daftar kartu kebiasaan, atau ajakan menambah bila masih kosong.
class HabitList extends StatelessWidget {
  const HabitList({super.key, required this.habits});

  final List<Habit> habits;

  @override
  Widget build(BuildContext context) {
    if (habits.isEmpty) return const _EmptyMessage();
    return Column(
      spacing: 10,
      children: [
        for (final habit in habits)
          HabitCard(key: ValueKey(habit.id), habit: habit),
      ],
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Text(
            'Belum ada kebiasaan. Mulai dari satu yang kecil dulu.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const HabitFormPage()),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Tambah kebiasaan'),
          ),
        ],
      ),
    );
  }
}
