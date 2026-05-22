import 'dart:convert';

class JwtUtils {
  static DateTime? getExpiry(String jwt) {
    try {
      final parts = jwt.split('.');
      if (parts.length != 3) return null;

      final payload = _decodeBase64Url(parts[1]);
      final map = json.decode(payload) as Map<String, dynamic>;

      final exp = map['exp'];
      if (exp is! num) return null;

      return DateTime.fromMillisecondsSinceEpoch(
        exp.toInt() * 1000,
        isUtc: true,
      );
    } catch (_) {
      return null;
    }
  }

  static bool isExpired(String jwt, {Duration clockSkew = Duration.zero}) {
    final exp = getExpiry(jwt);
    if (exp == null) return false; // exp yoksa expired sayma
    final now = DateTime.now().toUtc().add(clockSkew);
    return now.isAfter(exp);
  }

  static String _decodeBase64Url(String input) {
    var normalized = input.replaceAll('-', '+').replaceAll('_', '/');
    while (normalized.length % 4 != 0) {
      normalized += '=';
    }
    return utf8.decode(base64.decode(normalized));
  }
}
