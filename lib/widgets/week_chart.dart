import 'package:flutter/material.dart';

import '../utils/date_text.dart';

/// Grafik batang jumlah kebiasaan yang selesai setiap hari.
class WeekChart extends StatelessWidget {
  const WeekChart({
    super.key,
    required this.days,
    required this.values,
    required this.maxValue,
  });

  final List<DateTime> days;
  final List<int> values;

  /// Nilai untuk batang yang penuh, yaitu jumlah semua kebiasaan.
  final int maxValue;

  static const _maxHeight = 120.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < days.length; i++)
          Expanded(
            child: Tooltip(
              message: '${dayName(days[i])}: ${values[i]} selesai',
              triggerMode: TooltipTriggerMode.tap,
              child: Column(
                children: [
                  if (values[i] > 0) Text('${values[i]}'),
                  const SizedBox(height: 4),
                  Container(
                    width: 22,
                    // Hari tanpa centang tetap diberi garis tipis.
                    height: values[i] == 0
                        ? 2
                        : _maxHeight * values[i] / maxValue,
                    decoration: BoxDecoration(
                      color: values[i] == 0
                          ? colors.outlineVariant
                          : colors.primary,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FittedBox(child: Text(dayName(days[i]).substring(0, 3))),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
