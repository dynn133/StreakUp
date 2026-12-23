import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../pages/send_quote_page.dart';
import '../services/quote_repository.dart';

/// Kartu kutipan motivasi dari internet.
class QuoteCard extends StatefulWidget {
  const QuoteCard({super.key});

  @override
  State<QuoteCard> createState() => _QuoteCardState();
}

class _QuoteCardState extends State<QuoteCard> {
  late Future<QuoteResult?> _quote;

  @override
  void initState() {
    super.initState();
    // Dibuat di sini, bukan di build(), agar request tidak terkirim berulang.
    _quote = context.read<QuoteRepository>().current();
  }

  void _refresh() {
    setState(() {
      _quote = context.read<QuoteRepository>().refresh();
    });
  }

  Future<void> _openSend() async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SendQuotePage()));
    if (!mounted) return;
    setState(() {
      _quote = context.read<QuoteRepository>().current();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
        child: FutureBuilder<QuoteResult?>(
          future: _quote,
          builder: (context, snapshot) {
            final loading = snapshot.connectionState != ConnectionState.done;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _content(snapshot, loading: loading),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      tooltip: 'Kirim kutipan',
                      icon: const Icon(Icons.edit_note_rounded),
                      onPressed: _openSend,
                    ),
                    IconButton(
                      tooltip: 'Kutipan lain',
                      icon: const Icon(Icons.refresh_rounded),
                      onPressed: loading ? null : _refresh,
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Memilih isi kartu: loading, error, kosong, atau kutipannya.
  Widget _content(
    AsyncSnapshot<QuoteResult?> snapshot, {
    required bool loading,
  }) {
    if (loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(8),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (snapshot.hasError) {
      return Text('Kutipan gagal dimuat. ${snapshot.error}');
    }
    final result = snapshot.data;
    if (result == null) return const Text('Belum ada kutipan.');

    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text('"${result.quote.text}"', style: text.bodyLarge),
        Text(result.quote.author, style: text.labelLarge),
        if (result.fromStorage)
          Text(
            'Kutipan tersimpan, yang baru gagal dimuat.',
            style: text.bodySmall,
          ),
      ],
    );
  }
}
