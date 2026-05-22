import 'ai_recommend_response.dart';

class AiRecommendNearbyResponse {
  final DestinationCity destinationCity;
  final String reason;
  final AiRecommendResponse recommend;

  AiRecommendNearbyResponse({
    required this.destinationCity,
    required this.reason,
    required this.recommend,
  });

  factory AiRecommendNearbyResponse.fromJson(Map<String, dynamic> json) {
    return AiRecommendNearbyResponse(
      destinationCity: DestinationCity.fromJson(
        json['destinationCity'] as Map<String, dynamic>,
      ),
      reason: (json['reason'] ?? '').toString(),
      recommend: AiRecommendResponse.fromJson(
        json['recommend'] as Map<String, dynamic>,
      ),
    );
  }
}

class DestinationCity {
  final int id;
  final String name;
  final double distanceKm;

  DestinationCity({
    required this.id,
    required this.name,
    required this.distanceKm,
  });

  factory DestinationCity.fromJson(Map<String, dynamic> json) {
    return DestinationCity(
      id: json['id'] as int,
      name: (json['name'] ?? '').toString(),
      distanceKm: (json['distanceKm'] as num).toDouble(),
    );
  }
}
