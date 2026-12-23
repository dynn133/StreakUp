import 'package:flutter/material.dart';

import '../models/habit.dart';

/// Ikon jenis kebiasaan di dalam kotak berwarna.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon(this.category, {super.key});

  final HabitCategory category;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: category.color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(category.icon, color: Colors.white),
    );
  }
}
