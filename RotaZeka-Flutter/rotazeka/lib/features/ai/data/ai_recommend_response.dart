import 'ai_place_summary.dart';

class AiRecommendResponse {
  final String title;
  final String reason;
  final List<AiPlaceSummary> places;

  AiRecommendResponse({
    required this.title,
    required this.reason,
    required this.places,
  });

  factory AiRecommendResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['places'] as List<dynamic>? ?? []);
    return AiRecommendResponse(
      title: (json['title'] ?? '').toString(),
      reason: (json['reason'] ?? '').toString(),
      places: list
          .map((e) => AiPlaceSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
