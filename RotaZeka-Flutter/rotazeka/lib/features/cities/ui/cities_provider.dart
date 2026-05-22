import 'package:flutter/material.dart';
import '../data/cities_api.dart';
import '../data/city.dart';

class CitiesProvider extends ChangeNotifier {
  final CitiesApi api;

  CitiesProvider({required this.api});

  bool _isLoading = false;
  String? _error;
  List<City> _cities = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<City> get cities => List.unmodifiable(_cities);

  Future<void> loadCities({bool forceRefresh = false}) async {
    if (_isLoading) return;

    // Daha önce şehirler yüklendiyse gereksiz tekrar istek atma.
    if (_cities.isNotEmpty && !forceRefresh) return;

    _setLoading(true);
    _error = null;

    try {
      final result = await api.fetchCities();
      _cities = result;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshCities() async {
    await loadCities(forceRefresh: true);
  }

  void clearError() {
    if (_error == null) return;

    _error = null;
    notifyListeners();
  }

  void reset() {
    _isLoading = false;
    _error = null;
    _cities = [];
    notifyListeners();
  }

  void _setLoading(bool value) {
    if (_isLoading == value) return;

    _isLoading = value;
    notifyListeners();
  }
}
