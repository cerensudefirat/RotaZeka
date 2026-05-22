import 'place_summary.dart';

class CityDetail {
  final int id;
  final String name;
  final String plateCode;
  final int totalPlaceCount;
  final int visitedCount;
  final double visitedPercent;
  final List<PlaceSummary> top5;
  final List<PlaceSummary> top20;
  final List<PlaceSummary> others;

  CityDetail({
    required this.id,
    required this.name,
    required this.plateCode,
    required this.totalPlaceCount,
    required this.visitedCount,
    required this.visitedPercent,
    required this.top5,
    required this.top20,
    required this.others,
  });

  // -----------------------
  // Safe converters
  // -----------------------

  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? 0;
    if (v is double) return v.toInt();
    return 0;
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) {
      return double.tryParse(v.replaceAll(',', '.')) ?? 0.0;
    }
    return 0.0;
  }

  factory CityDetail.fromJson(Map<String, dynamic> json) {
    List<PlaceSummary> parseList(dynamic v) {
      if (v is! List) return [];
      return v
          .map((e) => PlaceSummary.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return CityDetail(
      id: _toInt(json["id"]),
      name: (json["name"] ?? "").toString(),
      plateCode: (json["plateCode"] ?? "").toString(),
      totalPlaceCount: _toInt(json["totalPlaceCount"]),
      visitedCount: _toInt(json["visitedCount"]),
      visitedPercent: _toDouble(json["visitedPercent"]),
      top5: parseList(json["top5"]),
      top20: parseList(json["top20"]),
      others: parseList(json["others"]),
    );
  }

  String get plateCodePretty => plateCode.padLeft(2, '0');
}
