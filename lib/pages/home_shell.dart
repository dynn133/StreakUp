import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/push_service.dart';
import '../state/auth_state.dart';
import 'habits_page.dart';
import 'home_page.dart';
import 'settings_page.dart';
import 'stats_page.dart';

/// Kerangka utama dengan BottomNavigationBar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _pages = [HomePage(), HabitsPage(), StatsPage(), SettingsPage()];

  int _index = 0;
  late final StreamSubscription<PushMessage> _messages;

  @override
  void initState() {
    super.initState();
    final push = context.read<PushService>();
    _messages = push.messages.listen(_showMessage);
    final user = context.read<AuthState>().user;
    if (user != null) unawaited(push.start(user.uid));
  }

  @override
  void dispose() {
    _messages.cancel();
    super.dispose();
  }

  void _showMessage(PushMessage message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${message.title}\n${message.body}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _index,
        onTap: (value) => setState(() => _index = value),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(
            icon: Icon(Icons.checklist),
            label: 'Kebiasaan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Statistik',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
