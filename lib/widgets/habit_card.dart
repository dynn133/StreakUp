import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../pages/habit_detail_page.dart';
import '../state/habit_state.dart';
import 'category_icon.dart';
import 'save_or_warn.dart';

/// Kartu satu kebiasaan. Kartu ditekan untuk membuka detail, sedangkan
/// lingkaran di kanan ditekan untuk mencentang hari ini.
class HabitCard extends StatelessWidget {
  const HabitCard({super.key, required this.habit});

  final Habit habit;

  void _openDetail(BuildContext context) {
    Navigator.of(context).push(
      // Object Habit dikirim ke halaman detail lewat constructor.
      MaterialPageRoute<void>(builder: (_) => HabitDetailPage(habit: habit)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HabitState>();
    final done = state.isDone(habit.id, state.today);
    final streak = state.streakOf(habit.id);
    final week = '${state.doneThisWeek(habit.id)}/${habit.targetPerWeek} hari';

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
        onTap: () => _openDetail(context),
        leading: CategoryIcon(habit.category),
        title: Text(
          habit.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(streak == 0 ? week : '$week, streak $streak'),
        trailing: IconButton(
          tooltip: done ? 'Batalkan centang' : 'Tandai selesai',
          iconSize: 32,
          color: Theme.of(context).colorScheme.primary,
          icon: Icon(done ? Icons.check_circle_rounded : Icons.circle_outlined),
          onPressed: () =>
              saveOrWarn(context, () => state.toggle(habit.id, state.today)),
        ),
      ),
    );
  }
}
