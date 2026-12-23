import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/settings_state.dart';
import '../utils/validators.dart';
import '../widgets/auth_layout.dart';
import '../widgets/password_field.dart';
import 'main_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email;

  @override
  void initState() {
    super.initState();
    // Email terakhir diisikan otomatis. Kata sandi tidak pernah disimpan.
    _email = TextEditingController(
      text: context.read<SettingsState>().lastEmail,
    );
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  /// Tahap 1 hanya memeriksa isian form, akunnya belum diperiksa.
  /// Login sebenarnya memakai Firebase Authentication pada Tahap 5.
  void _login() {
    if (!_formKey.currentState!.validate()) return;
    context.read<SettingsState>().rememberEmail(_email.text.trim());
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainPage()),
    );
  }

  void _openRegister() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const RegisterPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthLayout(
        title: 'KebiasaanKu',
        subtitle: 'Masuk untuk melanjutkan kebiasaan baikmu.',
        child: Form(
          key: _formKey,
          child: Column(
            spacing: 16,
            children: [
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: validateEmail,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
              ),
              const PasswordField(),
              FilledButton(onPressed: _login, child: const Text('Masuk')),
              TextButton(
                onPressed: _openRegister,
                child: const Text('Belum punya akun? Daftar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
