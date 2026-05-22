import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/me_models.dart';
import '../data/profile_api.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileApi api;

  ProfileProvider({required this.api});

  bool _loading = false;
  String? _error;
  MeResponse? _me;

  bool get loading => _loading;
  String? get error => _error;
  MeResponse? get me => _me;

  Future<void> load() async {
    if (_loading) return;

    _setLoading(true);
    _error = null;

    try {
      if (kDebugMode) {
        debugPrint('👤 ProfileProvider.load başladı');
      }

      final result = await api.getMe();
      _me = result;

      if (kDebugMode) {
        debugPrint('👤 ProfileProvider.load başarılı');
        debugPrint('👤 Email: ${result.email}');
        debugPrint('👤 VisitedCities count: ${result.visitedCities.length}');
        for (final city in result.visitedCities) {
          debugPrint(
            '👤 City: ${city.cityName} | cityId=${city.cityId} | count=${city.visitedPlaceCount}',
          );
        }
      }
    } catch (e, s) {
      _error = e.toString();

      if (kDebugMode) {
        debugPrint('❌ ProfileProvider.load error: $e');
        debugPrintStack(stackTrace: s);
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> saveName(String firstName, String lastName) async {
    if (_loading) return;

    _setLoading(true);
    _error = null;

    try {
      await api.updateMe(
        firstName: firstName.trim(),
        lastName: lastName.trim(),
      );

      final result = await api.getMe();
      _me = result;
    } catch (e, s) {
      _error = e.toString();

      if (kDebugMode) {
        debugPrint('❌ ProfileProvider.saveName error: $e');
        debugPrintStack(stackTrace: s);
      }
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    if (_error == null) return;

    _error = null;
    notifyListeners();
  }

  void reset() {
    _loading = false;
    _error = null;
    _me = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    if (_loading == value) return;

    _loading = value;
    notifyListeners();
  }
}
