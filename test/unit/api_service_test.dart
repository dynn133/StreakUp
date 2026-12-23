import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/services/api_service.dart';
import 'package:kebiasaanku/services/quote_repository.dart';
import 'package:kebiasaanku/storage/preferences_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_api.dart';

Matcher _failsWith(String text) => throwsA(
  isA<ApiException>().having((e) => e.message, 'message', contains(text)),
);

void main() {
  test('createHabit mengirim POST berisi JSON kebiasaan', () async {
    late http.Request sent;
    final api = ApiService(
      client: MockClient((request) async {
        sent = request;
        return http.Response('{}', 201);
      }),
    );
    const habit = Habit(id: 'a', name: 'Belajar', targetPerWeek: 5);
    await api.createHabit(habit);
    expect(sent.method, 'POST');
    expect(jsonDecode(sent.body), habit.toJson());
  });

  test('kegagalan diubah menjadi pesan yang jelas', () async {
    ApiService reply(String body, int status) => ApiService(
      client: MockClient((_) async => http.Response(body, status)),
    );

    await expectLater(reply('', 500).fetchQuote(), _failsWith('500'));
    await expectLater(reply('<html>', 200).fetchQuote(), _failsWith('dibaca'));
    await expectLater(reply('{}', 200).fetchQuote(), _failsWith('dibaca'));

    final slow = ApiService(
      client: MockClient((_) => Completer<http.Response>().future),
      timeout: const Duration(milliseconds: 10),
    );
    await expectLater(slow.fetchQuote(), _failsWith('terlalu lama'));
  });

  test('kutipan terakhir dipakai saat offline', () async {
    SharedPreferences.setMockInitialValues({});
    final server = FakeServer()..online = false;
    final repository = QuoteRepository(
      server.api,
      await PreferencesStorage.open(),
    );
    await expectLater(repository.load(), _failsWith('internet'));

    server.online = true;
    expect((await repository.load()).fromCache, isFalse);

    server.online = false;
    final cached = await repository.load();
    expect(cached.fromCache, isTrue);
    expect(cached.quote.text, 'Terus maju');
  });
}
