import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:rotazeka/core/http/api_client.dart';

import '../../../core/network/config/api_config.dart';
import 'me_models.dart';

class ProfileApi {
  final ApiClient _client;

  ProfileApi(this._client);

  Future<MeResponse> getMe() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/me');

    if (kDebugMode) {
      debugPrint('👤 GET ME URL: $uri');
    }

    final res = await _client.get(uri);

    if (kDebugMode) {
      debugPrint('👤 GET ME STATUS: ${res.statusCode}');
      debugPrint('👤 GET ME BODY: ${res.body}');
    }

    if (res.statusCode != 200) {
      throw Exception('GetMe failed: ${res.statusCode} ${res.body}');
    }

    final decoded = jsonDecode(res.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('GetMe response formatı hatalı: ${res.body}');
    }

    return MeResponse.fromJson(decoded);
  }

  Future<void> updateMe({
    required String firstName,
    required String lastName,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/me');

    if (kDebugMode) {
      debugPrint('👤 UPDATE ME URL: $uri');
      debugPrint('👤 UPDATE ME BODY: firstName=$firstName lastName=$lastName');
    }

    final res = await _client.put(
      uri,
      body: {'firstName': firstName, 'lastName': lastName},
    );

    if (kDebugMode) {
      debugPrint('👤 UPDATE ME STATUS: ${res.statusCode}');
      debugPrint('👤 UPDATE ME BODY: ${res.body}');
    }

    if (res.statusCode != 204) {
      throw Exception('UpdateMe failed: ${res.statusCode} ${res.body}');
    }
  }
}
