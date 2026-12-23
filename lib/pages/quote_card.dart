import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/quote_repository.dart';

/// Kartu kutipan motivasi: menangani loading, error, kosong, dan offline.
class QuoteCard extends StatefulWidget {
  const QuoteCard({super.key});

  @override
  State<QuoteCard> createState() => _QuoteCardState();
}

class _QuoteCardState extends State<QuoteCard> {
  // Disimpan di state agar tidak meminta ulang setiap kali build.
  late Future<QuoteResult> _future = context.read<QuoteRepository>().load();

  void _reload() {
    setState(() {
      _future = context.read<QuoteRepository>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<QuoteResult>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Text('Memuat kutipan...');
            }
            if (snapshot.hasError) {
              return _withReload(Text('${snapshot.error}'));
            }
            final result = snapshot.data;
            if (result == null || result.quote.text.isEmpty) {
              return _withReload(const Text('Belum ada kutipan.'));
            }
            return _withReload(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(result.quote.text),
                  const SizedBox(height: 8),
                  Text(
                    result.quote.author,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (result.fromCache)
                    Text(
                      'Offline, menampilkan kutipan terakhir',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _withReload(Widget child) => Row(
    children: [
      Expanded(child: child),
      IconButton(
        tooltip: 'Muat kutipan lain',
        icon: const Icon(Icons.refresh),
        onPressed: _reload,
      ),
    ],
  );
}
