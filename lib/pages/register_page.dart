import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_profile.dart';
import '../state/account_state.dart';
import '../state/settings_state.dart';
import '../utils/validators.dart';
import '../widgets/auth_layout.dart';
import '../widgets/password_field.dart';
import '../widgets/profile_fields.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _age = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _age.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _email.text.trim();

    setState(() => _loading = true);
    final error = await context.read<AccountState>().register(
      name: _name.text.trim(),
      email: email,
      password: _password.text,
      profile: UserProfile(
        username: cleanUsername(_username.text),
        age: int.parse(_age.text),
      ),
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    context.read<SettingsState>().rememberEmail(email);
    // Menutup halaman ini. Di bawahnya AuthGate sudah membuka halaman utama.
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  String? _validateRepeat(String? value) =>
      value == _password.text ? null : 'Kata sandi tidak sama';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: AuthLayout(
        title: 'Buat akun',
        subtitle: 'Mulai bangun kebiasaan baik hari ini.',
        child: Form(
          key: _formKey,
          child: Column(
            spacing: 16,
            children: [
              ProfileFields(name: _name, username: _username, age: _age),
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
              PasswordField(
                label: 'Ulangi kata sandi',
                validator: _validateRepeat,
              ),
              FilledButton(
                onPressed: _loading ? null : _register,
                child: Text(_loading ? 'Membuat akun...' : 'Daftar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
