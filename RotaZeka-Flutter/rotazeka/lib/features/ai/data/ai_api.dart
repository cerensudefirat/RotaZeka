import 'dart:convert';
import 'package:rotazeka/core/http/api_client.dart';
import 'package:rotazeka/core/network/config/api_config.dart';
import 'ai_recommend_response.dart';
import 'ai_recommend_nearby_response.dart';

class AiApi {
  final ApiClient _client;
  AiApi({ApiClient? client}) : _client = client ?? ApiClient();

  Future<AiRecommendResponse> recommend({
    required String text,
    int? cityId,
    int limit = 8,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/Ai/recommend');

    final body = <String, dynamic>{'text': text, 'limit': limit};
    if (cityId != null) body['cityId'] = cityId;

    final res = await _client.post(uri, body: body);

    if (res.statusCode == 200) {
      final map = jsonDecode(res.body) as Map<String, dynamic>;
      return AiRecommendResponse.fromJson(map);
    }

    throw Exception('AI failed: ${res.statusCode} ${res.body}');
  }

  Future<AiRecommendNearbyResponse> recommendNearby({
    required String text,
    required int originCityId,
    int limit = 8,
    int candidateCount = 6,
    int maxDistanceKm = 350,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/Ai/recommendNearby');

    final body = <String, dynamic>{
      'originCityId': originCityId,
      'text': text,
      'candidateCount': candidateCount,
      'maxDistanceKm': maxDistanceKm,
    };

    final res = await _client.post(uri, body: body);

    if (res.statusCode == 200) {
      final map = jsonDecode(res.body) as Map<String, dynamic>;
      return AiRecommendNearbyResponse.fromJson(map);
    }

    throw Exception('AI nearby failed: ${res.statusCode} ${res.body}');
  }
}
