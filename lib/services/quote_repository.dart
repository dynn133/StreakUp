import '../models/quote.dart';
import '../storage/preferences_storage.dart';
import 'api_service.dart';

/// Hasil pemuatan kutipan. [fromCache] bernilai true saat API gagal dan
/// yang ditampilkan adalah kutipan terakhir yang tersimpan.
typedef QuoteResult = ({Quote quote, bool fromCache});

class QuoteRepository {
  const QuoteRepository(this._api, this._preferences);

  final ApiService _api;
  final PreferencesStorage _preferences;

  Future<QuoteResult> load() async {
    try {
      final quote = await _api.fetchQuote();
      await _preferences.saveLastQuote(quote);
      return (quote: quote, fromCache: false);
    } on ApiException {
      final cached = _preferences.lastQuote;
      if (cached == null) rethrow;
      return (quote: cached, fromCache: true);
    }
  }
}
