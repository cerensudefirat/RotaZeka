import 'dart:convert';
import 'package:rotazeka/core/http/api_client.dart';
import '../../../core/network/config/api_config.dart';
import 'city.dart';
import 'city_detail.dart';

class CitiesApi {
  final ApiClient _client;

  // Geriye uyumlu: dışarıdan client vermezsen yine çalışır
  CitiesApi({ApiClient? client}) : _client = client ?? ApiClient();

  Future<List<City>> fetchCities() async {
    final url = Uri.parse("${ApiConfig.baseUrl}/api/Cities");
    final response = await _client.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is! List) throw Exception("Beklenen liste gelmedi.");
      return decoded
          .map((e) => City.fromJson(e as Map<String, dynamic>))
          .toList()
          .cast<City>();
    } else {
      throw Exception("HTTP ${response.statusCode} ${response.body}");
    }
  }

  Future<CityDetail> fetchCityDetail(int cityId) async {
    final url = Uri.parse("${ApiConfig.baseUrl}/api/Cities/$cityId");
    final response = await _client.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) throw Exception("Beklenen obje gelmedi.");
      return CityDetail.fromJson(decoded.cast<String, dynamic>());
    } else {
      throw Exception("HTTP ${response.statusCode} ${response.body}");
    }
  }
}
