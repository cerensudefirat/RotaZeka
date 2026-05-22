import 'package:flutter/foundation.dart';
import 'package:rotazeka/core/http/api_client.dart';
import 'package:rotazeka/core/location/location_service.dart';
import 'package:rotazeka/core/location/distance_utils.dart';

import '../../../visited/data/visited_api.dart';
import '../data/place_detail.dart';
import '../data/place_detail_api.dart';

class PlaceDetailProvider extends ChangeNotifier {
  final PlaceDetailApi _api;
  final VisitedApi _visitedApi;

  PlaceDetailProvider({
    required ApiClient client,
    PlaceDetailApi? api,
    VisitedApi? visitedApi,
  }) : _api = api ?? PlaceDetailApi(client: client),
       _visitedApi = visitedApi ?? VisitedApi(client: client);

  bool _isLoading = false;
  String? _error;
  PlaceDetail? _place;

  bool _isVisiting = false;
  bool _isVisited = false;
  String? _visitedMessage;

  bool _isLocLoading = false;
  String? _distanceText;
  String? _etaWalkText;
  String? _etaDriveText;

  bool get isLoading => _isLoading;
  String? get error => _error;
  PlaceDetail? get place => _place;

  bool get isVisiting => _isVisiting;
  bool get isVisited => _isVisited;
  String? get visitedMessage => _visitedMessage;

  bool get isLocLoading => _isLocLoading;
  String? get distanceText => _distanceText;
  String? get etaWalkText => _etaWalkText;
  String? get etaDriveText => _etaDriveText;

  Future<void> fetch(int placeId) async {
    if (_isLoading) return;

    _setLoading(true);

    _error = null;
    _place = null;

    _isVisited = false;
    _visitedMessage = null;

    _resetDistanceState(notify: false);

    try {
      final result = await _api.getPlace(placeId);
      _place = result;

      notifyListeners();

      if (result.hasLocation) {
        await _loadDistanceForPlace(
          lat: result.latitude!,
          lng: result.longitude!,
        );
      }
    } on NotFoundException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Bir hata oluştu: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshDistance() async {
    final currentPlace = _place;

    if (currentPlace == null || !currentPlace.hasLocation) {
      return;
    }

    await _loadDistanceForPlace(
      lat: currentPlace.latitude!,
      lng: currentPlace.longitude!,
    );
  }

  Future<void> _loadDistanceForPlace({
    required double lat,
    required double lng,
  }) async {
    _setLocLoading(true);

    _distanceText = null;
    _etaWalkText = null;
    _etaDriveText = null;
    notifyListeners();

    try {
      final pos = await LocationService.getCurrentPosition();

      if (pos == null) {
        return;
      }

      final meters = DistanceUtils.distanceMeters(
        lat1: pos.latitude,
        lon1: pos.longitude,
        lat2: lat,
        lon2: lng,
      );

      _distanceText = DistanceUtils.formatDistance(meters);
      _etaWalkText = DistanceUtils.formatDuration(
        DistanceUtils.etaWalking(meters),
      );
      _etaDriveText = DistanceUtils.formatDuration(
        DistanceUtils.etaDriving(meters),
      );
    } catch (e, s) {
      debugPrint('❌ Distance calculation error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      _setLocLoading(false);
    }
  }

  Future<void> markVisited(int placeId) async {
    if (_isVisiting || _isVisited) return;

    _setVisiting(true);

    _visitedMessage = null;

    try {
      final msg = await _visitedApi.markVisited(placeId);
      _visitedMessage = msg;

      final lower = msg.toLowerCase();

      if (lower.contains('visited') ||
          lower.contains('already') ||
          lower.contains('gezildi') ||
          lower.contains('zaten')) {
        _isVisited = true;
      } else {
        // API başarılı döndüyse mesaj farklı olsa bile visited kabul etmek mantıklı.
        _isVisited = true;
      }
    } catch (e) {
      _visitedMessage = 'Visited kaydedilemedi: $e';
    } finally {
      _setVisiting(false);
    }
  }

  void clearError() {
    if (_error == null) return;

    _error = null;
    notifyListeners();
  }

  void reset() {
    _isLoading = false;
    _error = null;
    _place = null;

    _isVisiting = false;
    _isVisited = false;
    _visitedMessage = null;

    _resetDistanceState(notify: false);

    notifyListeners();
  }

  void _resetDistanceState({required bool notify}) {
    _isLocLoading = false;
    _distanceText = null;
    _etaWalkText = null;
    _etaDriveText = null;

    if (notify) {
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    if (_isLoading == value) return;

    _isLoading = value;
    notifyListeners();
  }

  void _setVisiting(bool value) {
    if (_isVisiting == value) return;

    _isVisiting = value;
    notifyListeners();
  }

  void _setLocLoading(bool value) {
    if (_isLocLoading == value) return;

    _isLocLoading = value;
    notifyListeners();
  }
}
