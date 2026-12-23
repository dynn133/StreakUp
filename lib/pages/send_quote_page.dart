import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/quote.dart';
import '../services/api_service.dart';
import '../services/quote_repository.dart';
import '../widgets/page_body.dart';

/// Form untuk mengirim kutipan ke server.
class SendQuotePage extends StatefulWidget {
  const SendQuotePage({super.key});

  @override
  State<SendQuotePage> createState() => _SendQuotePageState();
}

class _SendQuotePageState extends State<SendQuotePage> {
  final _formKey = GlobalKey<FormState>();
  final _text = TextEditingController();
  final _author = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    _author.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'Wajib diisi' : null;

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    final quote = Quote(text: _text.text.trim(), author: _author.text.trim());
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _sending = true);
    try {
      await context.read<QuoteRepository>().send(quote);
      messenger.showSnackBar(const SnackBar(content: Text('Kutipan terkirim')));
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal mengirim. ${error.message}')),
      );
      // Isian tetap ada agar pengguna bisa mencoba lagi.
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kirim kutipan')),
      body: Form(
        key: _formKey,
        child: PageBody(
          children: [
            TextFormField(
              controller: _text,
              validator: _required,
              minLines: 3,
              maxLines: 6,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Kutipan'),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _author,
              validator: _required,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Penulis'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Server yang dipakai adalah server latihan, jadi kutipan ini '
              'hanya tampil di HP kamu.',
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _sending ? null : _send,
              child: Text(_sending ? 'Mengirim...' : 'Kirim'),
            ),
          ],
        ),
      ),
    );
  }
}
