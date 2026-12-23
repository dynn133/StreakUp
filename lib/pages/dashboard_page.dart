import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/habit_state.dart';
import '../utils/date_text.dart';
import '../widgets/habit_list.dart';
import '../widgets/page_body.dart';
import '../widgets/quote_card.dart';
import '../widgets/today_summary_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HabitState>();
    final habits = state.habits;
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();

    return PageBody(
      children: [
        Text(
          greeting(now),
          style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        Text(longDate(now), style: text.bodyLarge),
        const SizedBox(height: 20),
        if (habits.isNotEmpty) ...[
          TodaySummaryCard(
            done: state.doneOn(state.today),
            total: habits.length,
          ),
          const SizedBox(height: 12),
        ],
        const QuoteCard(),
        const SizedBox(height: 24),
        Text('Kebiasaan hari ini', style: text.titleLarge),
        const SizedBox(height: 12),
        HabitList(habits: habits),
      ],
    );
  }
}
