import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/home_shell.dart';
import 'pages/login_page.dart';
import 'state/auth_state.dart';

/// Menentukan halaman awal berdasarkan status masuk pengguna.
/// Sesi disimpan oleh Firebase, sehingga pengguna tidak perlu masuk ulang.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final (ready, signedIn) = context.select(
      (AuthState s) => (s.ready, s.isSignedIn),
    );
    if (!ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return signedIn ? const HomeShell() : const LoginPage();
  }
}
