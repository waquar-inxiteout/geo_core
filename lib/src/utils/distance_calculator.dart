import 'dart:math' as math;

/// Mean Earth radius used by the Haversine formula.
const double earthRadiusMetres = 6371000;

const double _metresPerKilometre = 1000;

/// Great-circle distance between two coordinates, in metres.
///
/// [startLatitude], [startLongitude], [endLatitude], and [endLongitude]
/// are decimal degrees. The result does not depend on which point is
/// the source.
double calculateDistance({
  required double startLatitude,
  required double startLongitude,
  required double endLatitude,
  required double endLongitude,
}) {
  final startLatRadians = _degreesToRadians(startLatitude);
  final endLatRadians = _degreesToRadians(endLatitude);
  final latitudeDelta = _degreesToRadians(endLatitude - startLatitude);
  final longitudeDelta = _degreesToRadians(endLongitude - startLongitude);

  final haversine =
      math.pow(math.sin(latitudeDelta / 2), 2).toDouble() +
      math.cos(startLatRadians) *
          math.cos(endLatRadians) *
          math.pow(math.sin(longitudeDelta / 2), 2).toDouble();

  final centralAngle =
      2 * math.atan2(math.sqrt(haversine), math.sqrt(1 - haversine));
  return earthRadiusMetres * centralAngle;
}

/// Metres below 1 km, kilometres from 1 km upward.
///
/// Examples: `450 m`, `2.45 km`.
String formatDistance(double metres) {
  if (metres < _metresPerKilometre) {
    return '${metres.round()} m';
  }
  final kilometres = metres / _metresPerKilometre;
  return '${kilometres.toStringAsFixed(2)} km';
}

/// `Metres` below 1 km, otherwise `Kilometres`.
String distanceUnitName(double metres) {
  if (metres < _metresPerKilometre) {
    return 'Metres';
  }
  return 'Kilometres';
}

double _degreesToRadians(double degrees) {
  return degrees * math.pi / 180;
}
