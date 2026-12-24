import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/habit_state.dart';
import '../utils/date_text.dart';
import '../utils/habit_stats.dart';
import 'save_or_warn.dart';

/// Tujuh hari dalam minggu ini. Hari yang terlewat bisa dicentang menyusul,
/// tetapi hari yang belum tiba tidak bisa ditekan.
class WeekChecks extends StatelessWidget {
  const WeekChecks({super.key, required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HabitState>();

    return Row(
      children: [
        for (final day in weekOf(state.today))
          Expanded(
            child: Column(
              children: [
                FittedBox(child: Text(dayName(day).substring(0, 3))),
                IconButton(
                  tooltip: dayName(day),
                  padding: EdgeInsets.zero,
                  iconSize: 30,
                  color: Theme.of(context).colorScheme.primary,
                  icon: Icon(
                    state.isDone(habitId, day)
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                  ),
                  onPressed: day.isAfter(state.today)
                      ? null
                      : () => saveOrWarn(
                          context,
                          () => state.toggle(habitId, day),
                        ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
