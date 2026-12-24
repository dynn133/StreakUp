import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/habit_state.dart';

/// Ringkasan sejak awal memakai aplikasi, dihitung dari data HabitState.
class ProfileStats extends StatelessWidget {
  const ProfileStats({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HabitState>();
    final items = [
      ('${state.habits.length}', 'Kebiasaan aktif'),
      ('${state.totalDone}', 'Total selesai'),
      ('${state.bestStreak} hari', 'Streak terbaik'),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Tiga kolom butuh tempat lebih lebar bila hurufnya besar.
            final columnWidth = MediaQuery.textScalerOf(context).scale(90);
            if (constraints.maxWidth >= columnWidth * 3) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (value, label) in items)
                    Expanded(
                      child: Column(
                        children: [
                          _Value(value),
                          Text(label, textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                for (final (value, label) in items)
                  // Wrap: angkanya turun ke bawah bila satu baris tidak muat.
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [Text(label), _Value(value)],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Value extends StatelessWidget {
  const _Value(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.w700),
  );
}
