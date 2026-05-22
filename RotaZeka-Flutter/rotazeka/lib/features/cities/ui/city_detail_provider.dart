import 'package:flutter/material.dart';
import '../data/cities_api.dart';
import '../data/city_detail.dart';

class CityDetailProvider extends ChangeNotifier {
  final CitiesApi api;

  CityDetailProvider({required this.api});

  bool _isLoading = false;
  String? _error;
  CityDetail? _data;
  List<int> _highlightedPlaceIds = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  CityDetail? get data => _data;
  List<int> get highlightedPlaceIds => List.unmodifiable(_highlightedPlaceIds);

  bool isHighlighted(int placeId) {
    return _highlightedPlaceIds.contains(placeId);
  }

  void setHighlightedPlaceIds(List<int> ids) {
    final uniqueIds = ids.toSet().toList();

    _highlightedPlaceIds = uniqueIds;
    notifyListeners();
  }

  void clearHighlightedPlaces() {
    if (_highlightedPlaceIds.isEmpty) return;

    _highlightedPlaceIds = [];
    notifyListeners();
  }

  Future<void> load(int cityId, {bool keepHighlights = true}) async {
    if (_isLoading) return;

    _setLoading(true);
    _error = null;

    if (!keepHighlights) {
      _highlightedPlaceIds = [];
    }

    try {
      final result = await api.fetchCityDetail(cityId);
      _data = result;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refresh() async {
    final cityId = _data?.id;

    if (cityId == null) return;

    await load(cityId, keepHighlights: true);
  }

  void clearError() {
    if (_error == null) return;

    _error = null;
    notifyListeners();
  }

  void reset() {
    _isLoading = false;
    _error = null;
    _data = null;
    _highlightedPlaceIds = [];
    notifyListeners();
  }

  void _setLoading(bool value) {
    if (_isLoading == value) return;

    _isLoading = value;
    notifyListeners();
  }
}
