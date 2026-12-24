import 'package:flutter/material.dart';

import '../utils/app_info.dart';

/// Nama, versi, dan penjelasan singkat aplikasi.
class AboutCard extends StatelessWidget {
  const AboutCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          children: [
            ListTile(
              leading: Icon(
                Icons.task_alt_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text(appName),
              subtitle: const Text('Versi $appVersion'),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(appDescription),
            ),
          ],
        ),
      ),
    );
  }
}
