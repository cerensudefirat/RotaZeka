import 'dart:convert';
import 'package:rotazeka/core/http/api_client.dart';
import 'package:rotazeka/core/network/config/api_config.dart';
import 'place_detail.dart';

class PlaceDetailApi {
  final ApiClient _client;
  PlaceDetailApi({ApiClient? client}) : _client = client ?? ApiClient();

  Future<PlaceDetail> getPlace(int placeId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/Places/$placeId');
    final res = await _client.get(uri);

    if (res.statusCode == 200) {
      final map = jsonDecode(res.body) as Map<String, dynamic>;
      return PlaceDetail.fromJson(map);
    }

    if (res.statusCode == 404) {
      throw NotFoundException('Mekan bulunamadı');
    }

    throw Exception('Place detail failed: ${res.statusCode} ${res.body}');
  }
}

class NotFoundException implements Exception {
  final String message;
  NotFoundException(this.message);
}
