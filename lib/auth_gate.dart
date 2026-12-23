import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/login_page.dart';
import 'pages/main_page.dart';
import 'state/account_state.dart';

/// Menentukan halaman pertama: sudah masuk atau belum.
///
/// Sesi disimpan oleh Firebase, jadi pengguna tidak perlu masuk lagi setiap
/// membuka aplikasi.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountState>();
    if (!account.ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return account.user == null ? const LoginPage() : const MainPage();
  }
}
