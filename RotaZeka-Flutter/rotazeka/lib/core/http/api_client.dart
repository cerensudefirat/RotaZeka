import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../auth/token_store.dart';

class ApiClient {
  final TokenStore _tokenStore;

  /// 401 olursa bunu çağıracağız.
  final Future<void> Function()? onUnauthorized;

  ApiClient({TokenStore? tokenStore, this.onUnauthorized})
    : _tokenStore = tokenStore ?? TokenStore();

  static const Duration _timeout = Duration(seconds: 15);

  Future<Map<String, String>> _headers({Map<String, String>? extra}) async {
    final token = await _tokenStore.getToken();

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    if (extra != null) {
      headers.addAll(extra);
    }

    return headers;
  }

  Future<http.Response> get(Uri uri) async {
    debugPrint('➡️ GET: $uri');

    try {
      final res = await http
          .get(uri, headers: await _headers())
          .timeout(_timeout);

      debugPrint('⬅️ GET STATUS: ${res.statusCode}');
      debugPrint('⬅️ GET BODY: ${res.body}');

      return _handleAuth(res);
    } on TimeoutException {
      throw Exception('Sunucuya ulaşılamadı. GET zaman aşımına uğradı: $uri');
    } catch (e) {
      throw Exception('GET isteği başarısız: $e');
    }
  }

  Future<http.Response> post(Uri uri, {Object? body}) async {
    debugPrint('➡️ POST: $uri');
    debugPrint('➡️ POST BODY: ${body == null ? null : jsonEncode(body)}');

    try {
      final res = await http
          .post(
            uri,
            headers: await _headers(),
            body: body == null ? null : jsonEncode(body),
          )
          .timeout(_timeout);

      debugPrint('⬅️ POST STATUS: ${res.statusCode}');
      debugPrint('⬅️ POST BODY: ${res.body}');

      return _handleAuth(res);
    } on TimeoutException {
      throw Exception('Sunucuya ulaşılamadı. POST zaman aşımına uğradı: $uri');
    } catch (e) {
      throw Exception('POST isteği başarısız: $e');
    }
  }

  Future<http.Response> put(Uri uri, {Object? body}) async {
    debugPrint('➡️ PUT: $uri');
    debugPrint('➡️ PUT BODY: ${body == null ? null : jsonEncode(body)}');

    try {
      final res = await http
          .put(
            uri,
            headers: await _headers(),
            body: body == null ? null : jsonEncode(body),
          )
          .timeout(_timeout);

      debugPrint('⬅️ PUT STATUS: ${res.statusCode}');
      debugPrint('⬅️ PUT BODY: ${res.body}');

      return _handleAuth(res);
    } on TimeoutException {
      throw Exception('Sunucuya ulaşılamadı. PUT zaman aşımına uğradı: $uri');
    } catch (e) {
      throw Exception('PUT isteği başarısız: $e');
    }
  }

  Future<http.Response> _handleAuth(http.Response res) async {
    if (res.statusCode == 401) {
      debugPrint(
        '🚨 ApiClient: 401 yakalandı. onUnauthorized var mı? ${onUnauthorized != null}',
      );

      await _tokenStore.clearToken();

      debugPrint('✅ ApiClient: token silindi');

      if (onUnauthorized != null) {
        debugPrint('➡️ ApiClient: onUnauthorized çağırılıyor');
        await onUnauthorized!();
      } else {
        debugPrint('⚠️ ApiClient: onUnauthorized NULL, logout tetiklenemez');
      }
    }

    return res;
  }
}
