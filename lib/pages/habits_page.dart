import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/habit_state.dart';
import '../widgets/habit_list.dart';
import '../widgets/page_body.dart';
import 'habit_form_page.dart';

/// Daftar semua kebiasaan dengan tombol tambah.
class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final habits = context.watch<HabitState>().habits;

    return Scaffold(
      appBar: AppBar(title: const Text('Kebiasaan')),
      // Saat daftar kosong, tombol tambah sudah ada di tengah halaman.
      floatingActionButton: habits.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const HabitFormPage()),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah'),
            ),
      body: PageBody(
        children: [
          HabitList(habits: habits),
          // Ruang agar kartu terakhir tidak tertutup tombol tambah.
          const SizedBox(height: 72),
        ],
      ),
    );
  }
}
