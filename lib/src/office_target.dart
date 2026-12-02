/// The office another app wants to measure against.
///
/// Pass one of these into the location and clock-in providers. It is not
/// a live GPS reading.
class OfficeTarget {
  const OfficeTarget({
    required this.latitude,
    required this.longitude,
    this.geofenceRadiusMetres = 100,
    this.maxAccuracyMetres = 50,
  });

  /// Office latitude, in decimal degrees.
  final double latitude;

  /// Office longitude, in decimal degrees.
  final double longitude;

  /// How close the device must be, in metres, before clock-in is allowed.
  final double geofenceRadiusMetres;

  /// Largest GPS accuracy, in metres, that is still trusted for clock-in.
  final double maxAccuracyMetres;

  /// Label such as `37.7858°, -122.4064°`.
  String get label {
    final latitudeText = latitude.toStringAsFixed(4);
    final longitudeText = longitude.toStringAsFixed(4);
    return '$latitudeText°, $longitudeText°';
  }
}
