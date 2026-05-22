import 'package:rotazeka/core/http/api_client.dart';
import '../../../core/network/config/api_config.dart';

class VisitedApi {
  final ApiClient _client;

  // Geriye uyumlu: client verilmezse eskisi gibi çalışır
  VisitedApi({ApiClient? client}) : _client = client ?? ApiClient();

  Future<String> markVisited(int placeId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/Visited/$placeId');
    final res = await _client.post(uri);

    if (res.statusCode == 200) {
      return res.body; // "Visited saved" / "Already visited"
    }

    // 401 ise ApiClient zaten token silip onUnauthorized çağıracak (eğer o client provider'dan geldiyse)
    throw Exception('Visited failed: ${res.statusCode} ${res.body}');
  }
}
