import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_state.dart';

/// Form email dan kata sandi yang dipakai halaman Login dan Daftar.
class AuthForm extends StatefulWidget {
  const AuthForm({
    super.key,
    required this.buttonLabel,
    required this.onSubmit,
    this.confirmPassword = false,
  });

  final String buttonLabel;
  final bool confirmPassword;
  final Future<void> Function(String email, String password) onSubmit;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.onSubmit(_email.text.trim(), _password.text);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const Key('email'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
            validator: (value) {
              final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                  .hasMatch((value ?? '').trim());
              return valid ? null : 'Masukkan email yang benar';
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('password'),
            controller: _password,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Kata sandi'),
            validator: (value) =>
                (value ?? '').length < 6 ? 'Minimal 6 karakter' : null,
          ),
          if (widget.confirmPassword) ...[
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('confirmPassword'),
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Ulangi kata sandi'),
              validator: (value) =>
                  value == _password.text ? null : 'Kata sandi tidak sama',
            ),
          ],
          const SizedBox(height: 24),
          Consumer<AuthState>(
            builder: (context, auth, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (auth.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      auth.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                FilledButton(
                  onPressed: auth.loading ? null : _submit,
                  child: Text(
                    auth.loading ? 'Memproses...' : widget.buttonLabel,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
