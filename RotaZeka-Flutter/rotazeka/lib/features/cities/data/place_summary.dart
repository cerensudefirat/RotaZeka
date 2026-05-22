class PlaceSummary {
  final int id;
  final String name;
  final String shortDescription;
  final double? latitude;
  final double? longitude;

  PlaceSummary({
    required this.id,
    required this.name,
    required this.shortDescription,
    this.latitude,
    this.longitude,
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

  factory PlaceSummary.fromJson(Map<String, dynamic> json) {
    return PlaceSummary(
      id: _toInt(json["id"]),
      name: (json["name"] ?? "").toString(),
      shortDescription: (json["shortDescription"] ?? "").toString(),
      latitude: _toDouble(json["latitude"]),
      longitude: _toDouble(json["longitude"]),
    );
  }
}
