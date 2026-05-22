import 'package:flutter/foundation.dart';
import '../data/ai_api.dart';
import '../data/ai_recommend_response.dart';
import '../data/ai_place_summary.dart';
import '../data/ai_recommend_nearby_response.dart';

class AiProvider extends ChangeNotifier {
  final AiApi _api;
  AiProvider({required AiApi api}) : _api = api;

  bool isLoading = false;
  String? error;

  AiRecommendResponse? data;
  AiRecommendNearbyResponse? nearby;

  void clear() {
    error = null;
    data = null;
    nearby = null;
    notifyListeners();
  }

  Future<void> recommend({
    required String text,
    int? cityId,
    int limit = 8,
  }) async {
    isLoading = true;
    error = null;
    data = null;
    nearby = null;
    notifyListeners();

    try {
      data = await _api.recommend(text: text, cityId: cityId, limit: limit);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> recommendNearby({
    required String text,
    required int originCityId,
    int limit = 8,
    int candidateCount = 6,
    int maxDistanceKm = 350,
  }) async {
    isLoading = true;
    error = null;
    data = null;
    nearby = null;
    notifyListeners();

    try {
      nearby = await _api.recommendNearby(
        text: text,
        originCityId: originCityId,
        limit: limit,
        candidateCount: candidateCount,
        maxDistanceKm: maxDistanceKm,
      );

      // UI mevcut listeyi data üzerinden gösteriyor; nearby.recommend'i buraya koyuyoruz
      data = nearby!.recommend;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Gün 5-C: Rota Sırala (yakınlık)
  void sortPlacesByNearest() {
    final d = data;
    if (d == null) return;

    final withLoc = d.places
        .where((p) => p.latitude != null && p.longitude != null)
        .toList();
    final noLoc = d.places
        .where((p) => p.latitude == null || p.longitude == null)
        .toList();

    if (withLoc.length < 3) return;

    final sorted = <AiPlaceSummary>[];
    var current = withLoc.removeAt(0);
    sorted.add(current);

    while (withLoc.isNotEmpty) {
      withLoc.sort((a, b) {
        final da = _dist(
          current.latitude!,
          current.longitude!,
          a.latitude!,
          a.longitude!,
        );
        final db = _dist(
          current.latitude!,
          current.longitude!,
          b.latitude!,
          b.longitude!,
        );
        return da.compareTo(db);
      });
      current = withLoc.removeAt(0);
      sorted.add(current);
    }

    data = AiRecommendResponse(
      title: d.title,
      reason: d.reason,
      places: [...sorted, ...noLoc],
    );
    notifyListeners();
  }

  double _dist(double lat1, double lon1, double lat2, double lon2) {
    final dx = lat1 - lat2;
    final dy = lon1 - lon2;
    return (dx * dx + dy * dy); // hızlı (MVP)
  }
}
