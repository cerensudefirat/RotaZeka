import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:rotazeka/core/http/api_client.dart';
import 'package:rotazeka/core/auth/token_store.dart';
import '../../../core/network/config/api_config.dart';

class AuthApi {
  final ApiClient _client;
  final TokenStore _tokenStore;

  AuthApi({required ApiClient client, required TokenStore tokenStore})
    : _client = client,
      _tokenStore = tokenStore;

  Future<void> register(
    String email,
    String password,
    String firstName,
    String lastName,
  ) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/Auth/register');
    final res = await _client.post(
      uri,
      body: {
        'email': email,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
      },
    );

    if (res.statusCode == 200) {
      await _saveTokenFromResponse(res.body, tag: 'REGISTER'); // ✅ await
      return;
    }

    throw Exception('Register failed: ${res.statusCode} ${res.body}');
  }

  Future<void> login(String email, String password) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/Auth/login');
    final res = await _client.post(
      uri,
      body: {'email': email, 'password': password},
    );

    if (res.statusCode == 200) {
      await _saveTokenFromResponse(res.body, tag: 'LOGIN'); // ✅ await
      return;
    }

    throw Exception('Login failed: ${res.statusCode} ${res.body}');
  }

  Future<void> _saveTokenFromResponse(
    String body, {
    required String tag,
  }) async {
    if (kDebugMode) {
      debugPrint('🟦 $tag RESPONSE BODY: $body');
    }

    final map = jsonDecode(body) as Map<String, dynamic>;

    final token =
        (map['token'] ??
                map['Token'] ??
                map['accessToken'] ??
                map['access_token'] ??
                map['jwt'] ??
                map['JWT'] ??
                '')
            .toString();

    if (token.isEmpty) {
      throw Exception('Token boş geldi. Response: $body');
    }

    await _tokenStore.saveToken(token);

    if (kDebugMode) {
      final saved = await _tokenStore.getToken();
      debugPrint('✅ TOKEN SAVED? ${saved != null && saved.isNotEmpty}');
    }
  }
}
