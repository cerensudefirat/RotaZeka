import 'package:flutter/foundation.dart';
import 'package:rotazeka/core/auth/token_store.dart';
import 'package:rotazeka/features/auth/data/auth_api.dart';
import 'package:rotazeka/features/auth/jwt_utils.dart';

class AuthProvider extends ChangeNotifier {
  final AuthApi _api;
  final TokenStore _store;

  bool _isLoading = false;
  bool _isAuthenticated = false;
  bool _isCheckingAuth = true;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  bool get isCheckingAuth => _isCheckingAuth;

  AuthProvider({required AuthApi api, required TokenStore store})
    : _api = api,
      _store = store;

  /// Uygulama ilk açıldığında token var mı, süresi geçmiş mi kontrol eder.
  Future<void> checkAuth() async {
    _setCheckingAuth(true);

    try {
      final token = await _store.getToken();

      if (token == null || token.trim().isEmpty) {
        _setAuthenticated(false);
        return;
      }

      final expired = JwtUtils.isExpired(
        token,
        clockSkew: const Duration(seconds: 15),
      );

      if (expired) {
        await logout(reason: 'token_expired');
        return;
      }

      _setAuthenticated(true);
    } catch (e, s) {
      debugPrint('❌ checkAuth error: $e');
      debugPrintStack(stackTrace: s);

      await logout(reason: 'check_auth_failed');
    } finally {
      _setCheckingAuth(false);
    }
  }

  Future<void> login(String email, String password) async {
    await _runLoading(() async {
      final cleanEmail = email.trim();
      final cleanPassword = password.trim();

      debugPrint('🔐 login() start email=$cleanEmail');

      if (cleanEmail.isEmpty || cleanPassword.isEmpty) {
        throw Exception('Email ve şifre boş olamaz.');
      }

      await _api.login(cleanEmail, cleanPassword);

      final token = await _store.getToken();

      if (token == null || token.trim().isEmpty) {
        _setAuthenticated(false);
        throw Exception('Token kaydedilemedi. TokenStore boş.');
      }

      final expired = JwtUtils.isExpired(
        token,
        clockSkew: const Duration(seconds: 15),
      );

      if (expired) {
        await logout(reason: 'token_expired_after_login');
        throw Exception('Token süresi geçmiş görünüyor. Tekrar giriş yap.');
      }

      _setAuthenticated(true);

      debugPrint('✅ login() success');
    });
  }

  Future<void> register(
    String email,
    String password,
    String firstName,
    String lastName,
  ) async {
    await _runLoading(() async {
      final cleanEmail = email.trim();
      final cleanPassword = password.trim();
      final cleanFirstName = firstName.trim();
      final cleanLastName = lastName.trim();

      debugPrint('📝 register() start email=$cleanEmail');

      if (cleanFirstName.isEmpty || cleanFirstName.length > 50) {
        throw Exception('Lütfen geçerli bir ad gir.');
      }

      if (cleanLastName.isEmpty || cleanLastName.length > 50) {
        throw Exception('Lütfen geçerli bir soyad gir.');
      }

      if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
        throw Exception('Lütfen geçerli bir email gir.');
      }

      if (cleanPassword.length < 4) {
        throw Exception('Şifre çok kısa.');
      }

      await _api.register(
        cleanEmail,
        cleanPassword,
        cleanFirstName,
        cleanLastName,
      );

      final token = await _store.getToken();

      if (token == null || token.trim().isEmpty) {
        _setAuthenticated(false);
        debugPrint('ℹ️ register() done but no token. User must login.');
        return;
      }

      final expired = JwtUtils.isExpired(
        token,
        clockSkew: const Duration(seconds: 15),
      );

      if (expired) {
        await logout(reason: 'token_expired_after_register');
        return;
      }

      _setAuthenticated(true);

      debugPrint('✅ register() success and authenticated');
    });
  }

  Future<void> logout({String? reason}) async {
    debugPrint('👋 logout() called. reason=$reason');

    await _store.clearToken();

    _setAuthenticated(false);
  }

  // -----------------------
  // Helpers
  // -----------------------

  Future<void> _runLoading(Future<void> Function() action) async {
    _setLoading(true);

    try {
      await action();
    } catch (e, s) {
      debugPrint('❌ AuthProvider error: $e');
      debugPrintStack(stackTrace: s);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  void _setAuthenticated(bool value) {
    if (_isAuthenticated == value) return;

    _isAuthenticated = value;
    notifyListeners();
  }

  void _setLoading(bool value) {
    if (_isLoading == value) return;

    _isLoading = value;
    notifyListeners();
  }

  void _setCheckingAuth(bool value) {
    if (_isCheckingAuth == value) return;

    _isCheckingAuth = value;
    notifyListeners();
  }
}
