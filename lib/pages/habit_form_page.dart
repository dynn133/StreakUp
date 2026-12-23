import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../state/habit_state.dart';

/// Form tambah kebiasaan, atau edit bila [habit] diisi.
class HabitFormPage extends StatefulWidget {
  const HabitFormPage({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitFormPage> createState() => _HabitFormPageState();
}

class _HabitFormPageState extends State<HabitFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.habit?.name);
  late int _target = widget.habit?.targetPerWeek ?? 7;
  late int? _reminder = widget.habit?.reminderMinutes;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final minutes = _reminder ?? 7 * 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (picked == null || !mounted) return;
    setState(() => _reminder = picked.hour * 60 + picked.minute);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<HabitState>();
    final name = _name.text.trim();
    final existing = widget.habit;
    if (existing == null) {
      state.addHabit(
        name: name,
        targetPerWeek: _target,
        reminderMinutes: _reminder,
      );
    } else {
      state.updateHabit(
        Habit(
          id: existing.id,
          name: name,
          targetPerWeek: _target,
          reminderMinutes: _reminder,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final reminder = _reminder;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.habit == null ? 'Tambah kebiasaan' : 'Edit kebiasaan',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('habitName'),
              controller: _name,
              maxLength: 50,
              decoration: const InputDecoration(
                labelText: 'Nama kebiasaan',
                hintText: 'Contoh: Belajar 30 menit',
              ),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            Text('Target: $_target hari per minggu'),
            Slider(
              value: _target.toDouble(),
              min: 1,
              max: 7,
              divisions: 6,
              label: '$_target',
              onChanged: (value) => setState(() => _target = value.round()),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Jam pengingat'),
              subtitle: Text(
                reminder == null
                    ? 'Tanpa pengingat'
                    : TimeOfDay(
                        hour: reminder ~/ 60,
                        minute: reminder % 60,
                      ).format(context),
              ),
              trailing: reminder == null
                  ? const Icon(Icons.schedule)
                  : IconButton(
                      tooltip: 'Hapus pengingat',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _reminder = null),
                    ),
              onTap: _pickTime,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Simpan')),
          ],
        ),
      ),
    );
  }
}
