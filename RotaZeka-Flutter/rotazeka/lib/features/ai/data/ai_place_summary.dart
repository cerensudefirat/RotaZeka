class AiPlaceSummary {
  final int id;
  final String name;
  final String category;
  final String shortDescription;
  final double? latitude;
  final double? longitude;

  AiPlaceSummary({
    required this.id,
    required this.name,
    required this.category,
    required this.shortDescription,
    this.latitude,
    this.longitude,
  });

  factory AiPlaceSummary.fromJson(Map<String, dynamic> json) {
    return AiPlaceSummary(
      id: json['id'] as int,
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      shortDescription: (json['shortDescription'] ?? '').toString(),
      latitude: (json['latitude'] is num)
          ? (json['latitude'] as num).toDouble()
          : null,
      longitude: (json['longitude'] is num)
          ? (json['longitude'] as num).toDouble()
          : null,
    );
  }
}
