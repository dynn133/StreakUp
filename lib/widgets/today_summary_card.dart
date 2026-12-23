import 'package:flutter/material.dart';

/// Kartu ringkasan hari ini dengan lingkaran kemajuan.
class TodaySummaryCard extends StatelessWidget {
  const TodaySummaryCard({super.key, required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kemajuan hari ini',
                    style: text.titleMedium?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$done dari $total selesai',
                    style: text.headlineSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SizedBox.square(
              dimension: 64,
              child: CircularProgressIndicator(
                value: total == 0 ? 0 : done / total,
                strokeWidth: 8,
                strokeCap: StrokeCap.round,
                color: colors.primary,
                backgroundColor: colors.surface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
