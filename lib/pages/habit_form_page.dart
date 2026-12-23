import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../state/habit_state.dart';
import '../utils/date_text.dart';
import '../utils/validators.dart';
import '../widgets/page_body.dart';

/// Form untuk menambah atau mengedit kebiasaan.
/// Bila [habit] diisi, form dipakai untuk mengedit.
class HabitFormPage extends StatefulWidget {
  const HabitFormPage({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitFormPage> createState() => _HabitFormPageState();
}

class _HabitFormPageState extends State<HabitFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late HabitCategory _category;
  late int _target;
  TimeOfDay? _reminder;

  /// Mencegah data tersimpan dua kali bila tombol ditekan cepat.
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _name = TextEditingController(text: habit?.name);
    _category = habit?.category ?? HabitCategory.belajar;
    _target = habit?.targetPerWeek ?? 7;
    _reminder = habit?.reminder;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickReminder() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _reminder ?? const TimeOfDay(hour: 7, minute: 0),
      helpText: 'Pilih jam pengingat',
      hourLabelText: 'Jam',
      minuteLabelText: 'Menit',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;
    setState(() => _reminder = time);
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    final oldHabit = widget.habit;
    final habit = Habit(
      // Id lama dipertahankan saat mengedit agar centangnya tidak hilang.
      id: oldHabit?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      category: _category,
      targetPerWeek: _target,
      reminder: _reminder,
    );

    final state = context.read<HabitState>();
    _saving = true;
    try {
      if (oldHabit == null) {
        await state.add(habit);
      } else {
        await state.update(habit);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      _saving = false;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final reminder = _reminder;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.habit == null ? 'Tambah kebiasaan' : 'Edit kebiasaan',
        ),
      ),
      body: Form(
        key: _formKey,
        child: PageBody(
          children: [
            TextFormField(
              controller: _name,
              validator: validateName,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nama kebiasaan',
                hintText: 'Contoh: Belajar 30 menit',
              ),
            ),
            const SizedBox(height: 12),
            Text('Jenis', style: text.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final category in HabitCategory.values)
                  ChoiceChip(
                    label: Text(category.label),
                    selected: category == _category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Target: $_target hari per minggu', style: text.titleMedium),
            Slider(
              value: _target.toDouble(),
              min: 1,
              max: 7,
              divisions: 6,
              label: '$_target',
              onChanged: (value) => setState(() => _target = value.round()),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                onTap: _pickReminder,
                leading: const Icon(Icons.alarm_rounded),
                title: const Text('Jam pengingat'),
                subtitle: Text(
                  reminder == null ? 'Belum diatur' : formatTime(reminder),
                ),
                trailing: reminder == null
                    ? null
                    : IconButton(
                        tooltip: 'Hapus jam pengingat',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() => _reminder = null),
                      ),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton(onPressed: _save, child: const Text('Simpan')),
          ],
        ),
      ),
    );
  }
}
