import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../state/habit_state.dart';
import '../utils/date_text.dart';
import '../widgets/category_icon.dart';
import '../widgets/number_card.dart';
import '../widgets/page_body.dart';
import '../widgets/save_or_warn.dart';
import '../widgets/week_checks.dart';
import 'habit_form_page.dart';

/// Rincian satu kebiasaan yang diterima dari halaman sebelumnya.
class HabitDetailPage extends StatelessWidget {
  const HabitDetailPage({super.key, required this.habit});

  final Habit habit;

  void _openEdit(BuildContext context, Habit current) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => HabitFormPage(habit: current)),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Habit current) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus kebiasaan?'),
        content: Text('"${current.name}" dan semua centangnya akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !context.mounted) return;
    final state = context.read<HabitState>();
    final deleted = await saveOrWarn(context, () => state.delete(current.id));
    if (deleted && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HabitState>();
    // Data terbaru dipakai agar hasil edit langsung terlihat. Bila sudah
    // dihapus, data awal dipakai sampai halaman ini selesai tertutup.
    final current = state.findById(habit.id) ?? habit;
    final reminder = current.reminder;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _openEdit(context, current),
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _confirmDelete(context, current),
          ),
        ],
      ),
      body: PageBody(
        children: [
          Row(
            children: [
              CategoryIcon(current.category),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(current.name, style: text.titleLarge),
                    Text(current.category.label),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: NumberCard(
                  value: '${state.streakOf(current.id)}',
                  label: 'Hari beruntun',
                ),
              ),
              Expanded(
                child: NumberCard(
                  value:
                      '${state.doneThisWeek(current.id)}/${current.targetPerWeek}',
                  label: 'Minggu ini',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Centang minggu ini', style: text.titleMedium),
          const SizedBox(height: 12),
          WeekChecks(habitId: current.id),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.alarm_rounded),
              title: const Text('Jam pengingat'),
              subtitle: Text(
                reminder == null ? 'Belum diatur' : formatTime(reminder),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
