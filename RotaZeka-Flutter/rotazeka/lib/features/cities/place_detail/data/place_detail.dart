class PlaceDetail {
  final int id;
  final String name;
  final String shortDescription;
  final double? latitude;
  final double? longitude;
  final String cityName;
  final String category;

  PlaceDetail({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.latitude,
    required this.longitude,
    required this.cityName,
    required this.category,
  });

  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? 0;
    if (v is double) return v.toInt();
    return 0;
  }

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v.replaceAll(',', '.'));
    return null;
  }

  factory PlaceDetail.fromJson(Map<String, dynamic> json) {
    return PlaceDetail(
      id: _toInt(json["id"]),
      name: (json["name"] ?? "").toString(),
      shortDescription: (json["shortDescription"] ?? "").toString(),
      latitude: _toDouble(json["latitude"]),
      longitude: _toDouble(json["longitude"]),
      cityName: (json["cityName"] ?? "").toString(),
      category: (json["category"] ?? "").toString(),
    );
  }

  bool get hasLocation =>
      latitude != null &&
      longitude != null &&
      (latitude != 0 || longitude != 0);
}
