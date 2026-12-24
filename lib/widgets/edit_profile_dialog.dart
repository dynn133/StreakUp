import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_profile.dart';
import '../state/account_state.dart';
import '../utils/validators.dart';
import 'profile_fields.dart';

/// Dialog untuk mengubah nama, username, dan umur.
/// Hasilnya true bila berhasil disimpan.
class EditProfileDialog extends StatefulWidget {
  const EditProfileDialog({
    super.key,
    required this.currentName,
    required this.currentProfile,
  });

  final String currentName;

  /// Null bila username dan umur belum pernah diisi.
  final UserProfile? currentProfile;

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.currentName);
  late final _username = TextEditingController(
    text: widget.currentProfile?.username,
  );
  late final _age = TextEditingController(
    text: widget.currentProfile?.age.toString(),
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _age.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await context.read<AccountState>().updateProfile(
      name: _name.text.trim(),
      profile: UserProfile(
        username: cleanUsername(_username.text),
        age: int.parse(_age.text),
      ),
    );
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
      return;
    }
    // Dialog tetap terbuka agar pengguna bisa mencoba lagi.
    setState(() {
      _saving = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;

    return AlertDialog(
      scrollable: true,
      title: const Text('Ubah profil'),
      content: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            ProfileFields(name: _name, username: _username, age: _age),
            if (error != null)
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
        ),
      ],
    );
  }
}
