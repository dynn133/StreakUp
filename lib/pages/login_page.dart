import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/account_state.dart';
import '../state/settings_state.dart';
import '../utils/validators.dart';
import '../widgets/auth_layout.dart';
import '../widgets/password_field.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  late final TextEditingController _email;
  bool _loading = false;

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
    _password.dispose();
    super.dispose();
  }

  /// Bila berhasil, AuthGate otomatis membuka halaman utama.
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _email.text.trim();
    context.read<SettingsState>().rememberEmail(email);

    setState(() => _loading = true);
    final error = await context.read<AccountState>().login(
      email,
      _password.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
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
              PasswordField(controller: _password),
              FilledButton(
                onPressed: _loading ? null : _login,
                child: Text(_loading ? 'Memeriksa...' : 'Masuk'),
              ),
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
