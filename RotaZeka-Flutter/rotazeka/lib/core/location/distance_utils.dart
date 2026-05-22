import 'dart:math';

class DistanceUtils {
  // Haversine distance (meters)
  static double distanceMeters({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    const r = 6371000.0; // Earth radius meters
    final dLat = _deg2rad(lat2 - lat1);
    final dLon = _deg2rad(lon2 - lon1);

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  static double _deg2rad(double deg) => deg * (pi / 180.0);

  static String formatDistance(double meters) {
    if (meters < 1000) return '${meters.round()} m';
    final km = meters / 1000.0;
    return '${km.toStringAsFixed(km < 10 ? 1 : 0)} km';
  }

  // Basic ETA with assumed speeds
  static Duration etaWalking(double meters) {
    const metersPerSecond = 1.4; // ~5 km/h
    return Duration(seconds: (meters / metersPerSecond).round());
  }

  static Duration etaDriving(double meters) {
    const metersPerSecond = 8.3; // ~30 km/h average city driving
    return Duration(seconds: (meters / metersPerSecond).round());
  }

  static String formatDuration(Duration d) {
    final minutes = d.inMinutes;
    if (minutes < 60) return '$minutes dk';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return '${h}s ${m}dk';
  }
}
