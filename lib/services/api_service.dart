import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/habit.dart';
import '../models/quote.dart';

/// Kesalahan API dengan pesan yang siap ditampilkan ke pengguna.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Seluruh akses REST API aplikasi.
class ApiService {
  ApiService({http.Client? client, this.timeout = const Duration(seconds: 10)})
    : _client = client ?? http.Client();

  static final quoteUrl = Uri.parse('https://dummyjson.com/quotes/random');
  static final habitUrl = Uri.parse(
    'https://jsonplaceholder.typicode.com/posts',
  );

  final http.Client _client;
  final Duration timeout;

  /// GET satu kutipan acak.
  Future<Quote> fetchQuote() => _guard(() async {
    final response = await _client.get(quoteUrl).timeout(timeout);
    _checkStatus(response, 200);
    return Quote.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  });

  /// POST kebiasaan baru. JSONPlaceholder hanya mensimulasikan penyimpanan:
  /// server membalas 201 tetapi datanya tidak benar-benar disimpan.
  Future<void> createHabit(Habit habit) => _guard(() async {
    final response = await _client
        .post(
          habitUrl,
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode(habit.toJson()),
        )
        .timeout(timeout);
    _checkStatus(response, 201);
  });

  void _checkStatus(http.Response response, int expected) {
    if (response.statusCode != expected) {
      throw ApiException('Server bermasalah (${response.statusCode}).');
    }
  }

  /// Menyeragamkan semua kegagalan menjadi [ApiException].
  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Server terlalu lama merespons.');
    } on FormatException {
      throw const ApiException('Data dari server tidak dapat dibaca.');
    } on TypeError {
      throw const ApiException('Data dari server tidak dapat dibaca.');
    } catch (_) {
      throw const ApiException('Tidak dapat terhubung ke internet.');
    }
  }
}
