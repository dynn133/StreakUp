import '../models/quote.dart';
import '../storage/settings_storage.dart';
import 'api_service.dart';

/// Kutipan yang ditampilkan dan asalnya: internet atau simpanan di HP.
class QuoteResult {
  const QuoteResult(this.quote, {this.fromStorage = false});

  final Quote quote;
  final bool fromStorage;
}

/// Menggabungkan internet dan penyimpanan HP untuk kutipan.
class QuoteRepository {
  QuoteRepository(this._api, this._storage);

  final ApiService _api;
  final SettingsStorage _storage;
  Future<QuoteResult?>? _current;

  /// Kutipan yang sedang dipakai. Disimpan agar berpindah menu tidak
  /// mengirim request baru.
  Future<QuoteResult?> current() => _current ??= _load();

  /// Mengambil kutipan lain dari internet.
  Future<QuoteResult?> refresh() => _current = _load();

  /// Mengirim kutipan pengguna, lalu memakainya sebagai kutipan saat ini.
  Future<void> send(Quote quote) async {
    final sent = await _api.sendQuote(quote);
    await _storage.setLastQuote(sent);
    _current = Future.value(QuoteResult(sent));
  }

  /// Bila internet gagal, kutipan terakhir yang tersimpan dipakai.
  /// Hasilnya null bila server mengirim kutipan kosong.
  Future<QuoteResult?> _load() async {
    try {
      final quote = await _api.fetchQuote();
      if (quote.text.trim().isEmpty) return null;
      await _storage.setLastQuote(quote);
      return QuoteResult(quote);
    } on ApiException {
      final saved = await _storage.getLastQuote();
      if (saved == null) rethrow;
      return QuoteResult(saved, fromStorage: true);
    }
  }
}
