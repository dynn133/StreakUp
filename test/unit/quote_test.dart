import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kebiasaanku/models/quote.dart';
import 'package:kebiasaanku/services/api_service.dart';
import 'package:kebiasaanku/services/quote_repository.dart';
import 'package:kebiasaanku/storage/settings_storage.dart';

import '../helpers/test_app.dart';

void main() {
  setUp(useMemoryPreferences);

  ApiService api(MockClientHandler server) => ApiService(
    client: MockClient(server),
    timeout: const Duration(milliseconds: 50),
  );
  QuoteRepository repository(MockClientHandler server) =>
      QuoteRepository(api(server), SettingsStorage());
  Matcher failsWith(String message) =>
      throwsA(isA<ApiException>().having((e) => e.message, 'pesan', message));

  Future<http.Response> offline(http.Request request) =>
      throw http.ClientException('tidak ada internet');

  group('ApiService', () {
    test('GET mengubah JSON menjadi Quote', () async {
      final quote = await api(quoteResponse).fetchQuote();
      expect(quote.text, 'Mulai saja');
      expect(quote.author, 'Ani');
    });

    test('POST mengirim isi kutipan sebagai JSON', () async {
      late http.Request sent;
      await api((request) {
        sent = request;
        return quoteResponse(request);
      }).sendQuote(const Quote(text: 'Pelan asal jalan', author: 'Budi'));

      expect(sent.method, 'POST');
      expect(jsonDecode(sent.body), {
        'quote': 'Pelan asal jalan',
        'author': 'Budi',
      });
    });

    test('setiap kegagalan punya pesan yang jelas', () async {
      await expectLater(
        api((_) async => http.Response('', 500)).fetchQuote(),
        failsWith('Server bermasalah (500).'),
      );
      await expectLater(
        api((_) async => http.Response('<html>', 200)).fetchQuote(),
        failsWith('Data dari server tidak bisa dibaca.'),
      );
      await expectLater(
        api((_) => Completer<http.Response>().future).fetchQuote(),
        failsWith('Server terlalu lama merespons.'),
      );
      await expectLater(
        api(offline).fetchQuote(),
        failsWith('Tidak bisa terhubung ke internet.'),
      );
    });
  });

  group('QuoteRepository', () {
    test('memakai kutipan tersimpan saat offline', () async {
      await repository(quoteResponse).current();

      final result = await repository(offline).current();
      expect(result?.quote.text, 'Mulai saja');
      expect(result?.fromStorage, isTrue);
    });

    test('gagal bila offline dan belum ada yang tersimpan', () {
      expect(
        repository(offline).current(),
        failsWith('Tidak bisa terhubung ke internet.'),
      );
    });

    test(
      'current hanya sekali memanggil server, refresh memanggil lagi',
      () async {
        var calls = 0;
        final quotes = repository((request) {
          calls++;
          return quoteResponse(request);
        });
        await quotes.current();
        await quotes.current();
        expect(calls, 1);
        await quotes.refresh();
        expect(calls, 2);
      },
    );
  });
}
