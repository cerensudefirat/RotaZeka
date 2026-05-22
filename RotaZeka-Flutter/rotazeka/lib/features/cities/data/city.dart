class City {
  final int id;
  final String name;
  final String plateCode; // ✅ artık string

  City({required this.id, required this.name, required this.plateCode});

  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? 0;
    if (v is double) return v.toInt();
    return 0;
  }

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: _toInt(json["id"]),
      name: (json["name"] ?? "").toString(),
      plateCode: (json["plateCode"] ?? "").toString(), // ✅ "00" korunur
    );
  }

  String get plateCodePretty => plateCode.padLeft(2, '0'); // ✅ her zaman 2 hane
}
