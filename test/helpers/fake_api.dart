import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kebiasaanku/services/api_service.dart';

/// Server tiruan. Ubah [online] untuk meniru kondisi tanpa internet.
class FakeServer {
  bool online = true;
  int postCount = 0;

  late final ApiService api = ApiService(client: MockClient(_handle));

  Future<http.Response> _handle(http.Request request) async {
    if (!online) throw http.ClientException('offline');
    if (request.method == 'POST') {
      postCount++;
      return http.Response('{"id": 101}', 201);
    }
    return http.Response('{"quote": "Terus maju", "author": "Anonim"}', 200);
  }
}
