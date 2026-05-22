class VisitedCityDto {
  final int cityId;
  final String cityName;
  final int visitedPlaceCount;

  VisitedCityDto({
    required this.cityId,
    required this.cityName,
    required this.visitedPlaceCount,
  });

  factory VisitedCityDto.fromJson(Map<String, dynamic> json) {
    return VisitedCityDto(
      cityId: _toInt(
        json['cityId'] ?? json['CityId'] ?? json['cityID'] ?? json['id'] ?? 0,
      ),
      cityName:
          (json['cityName'] ??
                  json['CityName'] ??
                  json['name'] ??
                  json['Name'] ??
                  '')
              .toString(),
      visitedPlaceCount: _toInt(
        json['visitedPlaceCount'] ??
            json['VisitedPlaceCount'] ??
            json['count'] ??
            json['Count'] ??
            0,
      ),
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;

    if (value is int) return value;

    if (value is double) return value.toInt();

    if (value is String) {
      return int.tryParse(value) ?? 0;
    }

    return 0;
  }
}

class MeResponse {
  final String email;
  final String? firstName;
  final String? lastName;
  final List<VisitedCityDto> visitedCities;

  MeResponse({
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.visitedCities,
  });

  factory MeResponse.fromJson(Map<String, dynamic> json) {
    final visitedRaw =
        json['visitedCities'] ??
        json['VisitedCities'] ??
        json['cities'] ??
        json['Cities'] ??
        [];

    final visitedList = visitedRaw is List ? visitedRaw : [];

    return MeResponse(
      email: (json['email'] ?? json['Email'] ?? '').toString(),
      firstName: json['firstName']?.toString() ?? json['FirstName']?.toString(),
      lastName: json['lastName']?.toString() ?? json['LastName']?.toString(),
      visitedCities: visitedList
          .whereType<Map>()
          .map((e) => VisitedCityDto.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}
