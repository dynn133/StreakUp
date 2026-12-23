import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/quote.dart';

/// Kesalahan API dengan pesan yang siap ditampilkan ke pengguna.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Satu-satunya tempat yang berhubungan langsung dengan internet.
class ApiService {
  /// [client] dan [timeout] bisa diganti saat pengujian.
  ApiService({http.Client? client, this.timeout = const Duration(seconds: 10)})
    : _client = client ?? http.Client();

  static final _randomQuoteUrl = Uri.parse(
    'https://dummyjson.com/quotes/random',
  );

  /// JSONPlaceholder adalah server latihan. Server membalas berhasil, tetapi
  /// datanya tidak benar-benar disimpan.
  static final _sendQuoteUrl = Uri.parse(
    'https://jsonplaceholder.typicode.com/posts',
  );

  final http.Client _client;
  final Duration timeout;

  /// GET: mengambil satu kutipan acak. Berhasil bila statusnya 200.
  Future<Quote> fetchQuote() =>
      _readQuote(_client.get(_randomQuoteUrl), successStatus: 200);

  /// POST: mengirim kutipan. Berhasil bila statusnya 201 (dibuat).
  Future<Quote> sendQuote(Quote quote) => _readQuote(
    _client.post(
      _sendQuoteUrl,
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(quote.toJson()),
    ),
    successStatus: 201,
  );

  /// Menunggu jawaban server lalu mengubahnya menjadi [Quote].
  /// Semua kegagalan diubah menjadi [ApiException].
  Future<Quote> _readQuote(
    Future<http.Response> request, {
    required int successStatus,
  }) async {
    final http.Response response;
    try {
      response = await request.timeout(timeout);
    } on TimeoutException {
      throw const ApiException('Server terlalu lama merespons.');
    } catch (_) {
      throw const ApiException('Tidak bisa terhubung ke internet.');
    }

    if (response.statusCode != successStatus) {
      throw ApiException('Server bermasalah (${response.statusCode}).');
    }

    try {
      return Quote.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } catch (_) {
      throw const ApiException('Data dari server tidak bisa dibaca.');
    }
  }
}
