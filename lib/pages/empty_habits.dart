import 'package:flutter/material.dart';

import 'habit_form_page.dart';

/// Tampilan saat pengguna belum memiliki kebiasaan.
class EmptyHabits extends StatelessWidget {
  const EmptyHabits({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Text(
            'Belum ada kebiasaan. Mulai dari satu yang mudah.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const HabitFormPage()),
            ),
            child: const Text('Buat kebiasaan'),
          ),
        ],
      ),
    );
  }
}
