import 'package:flutter/material.dart';

import '../utils/validators.dart';

/// Kolom kata sandi dengan tombol untuk menampilkan atau menyembunyikan isi.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    this.label = 'Kata sandi',
    this.controller,
    this.validator = validatePassword,
  });

  final String label;
  final TextEditingController? controller;
  final String? Function(String?) validator;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      validator: widget.validator,
      obscureText: _hidden,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        suffixIcon: IconButton(
          tooltip: _hidden ? 'Tampilkan' : 'Sembunyikan',
          icon: Icon(
            _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
    );
  }
}
