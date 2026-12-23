import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_state.dart';
import 'auth_form.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar akun')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: AuthForm(
          buttonLabel: 'Daftar',
          confirmPassword: true,
          onSubmit: (email, password) async {
            final ok = await context.read<AuthState>().register(
              email,
              password,
            );
            // AuthGate di bawah halaman ini sudah menampilkan Beranda.
            if (ok && context.mounted) Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}
