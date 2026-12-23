import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../helpers/test_app.dart';

void main() {
  Future<void> fillAndSend(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Kirim kutipan'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Pelan asal jalan',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'Budi');
    await tester.tap(find.text('Kirim'));
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan loading lalu kutipan', (tester) async {
    final answer = Completer<http.Response>();
    await openApp(tester, server: (_) => answer.future);
    await tester.enterText(find.byType(TextFormField).at(0), 'a@contoh.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'rahasia');
    await tester.tap(find.text('Masuk'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('"Mulai saja"'), findsNothing);
    // Satu lingkaran milik ringkasan hari ini, satu lagi milik kutipan.
    expect(find.byType(CircularProgressIndicator), findsNWidgets(2));

    answer.complete(
      http.Response('{"quote":"Mulai saja","author":"Ani"}', 200),
    );
    await tester.pumpAndSettle();
    expect(find.text('"Mulai saja"'), findsOneWidget);
    expect(find.text('Ani'), findsOneWidget);
  });

  testWidgets('error bisa dicoba lagi', (tester) async {
    var status = 500;
    await login(
      tester,
      server: (_) async =>
          http.Response('{"quote":"Mulai saja","author":"Ani"}', status),
    );
    expect(
      find.text('Kutipan gagal dimuat. Server bermasalah (500).'),
      findsOneWidget,
    );

    status = 200;
    await tester.tap(find.byTooltip('Kutipan lain'));
    await tester.pumpAndSettle();
    expect(find.text('"Mulai saja"'), findsOneWidget);
  });

  testWidgets('kutipan kosong punya pesan sendiri', (tester) async {
    await login(
      tester,
      server: (_) async => http.Response('{"quote":"","author":""}', 200),
    );
    expect(find.text('Belum ada kutipan.'), findsOneWidget);
  });

  testWidgets('kutipan yang dikirim tampil di Beranda', (tester) async {
    await login(tester);
    await fillAndSend(tester);
    expect(find.text('Kutipan terkirim'), findsOneWidget);
    expect(find.text('"Pelan asal jalan"'), findsOneWidget);
  });

  testWidgets('gagal mengirim tidak menghapus isian', (tester) async {
    await login(
      tester,
      server: (request) async => request.method == 'POST'
          ? http.Response('', 500)
          : quoteResponse(request),
    );
    await fillAndSend(tester);
    expect(
      find.text('Gagal mengirim. Server bermasalah (500).'),
      findsOneWidget,
    );
    expect(find.text('Pelan asal jalan'), findsOneWidget);
  });
}
