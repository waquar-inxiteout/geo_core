/// Clock-in payload for a backend to validate on its own.
///
/// The phone can preview the geofence, but it must not be the only check.
/// A server should recompute the distance from [latitude] and [longitude]
/// to its own copy of the office coordinates, then accept or reject this
/// request. [distanceFromOfficeMetres] is the phone's preview, not proof.
class AttendanceRequest {
  const AttendanceRequest({
    required this.latitude,
    required this.longitude,
    required this.accuracyMetres,
    required this.distanceFromOfficeMetres,
    required this.officeLatitude,
    required this.officeLongitude,
    required this.allowedRadiusMetres,
    required this.capturedAt,
    required this.isMocked,
  });

  final double latitude;
  final double longitude;
  final double accuracyMetres;
  final double distanceFromOfficeMetres;
  final double officeLatitude;
  final double officeLongitude;
  final double allowedRadiusMetres;
  final DateTime capturedAt;

  /// Platform mock-location flag. The server should reject a true value.
  final bool isMocked;

  Map<String, Object> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'accuracyMetres': accuracyMetres,
      'distanceFromOfficeMetres': distanceFromOfficeMetres,
      'officeLatitude': officeLatitude,
      'officeLongitude': officeLongitude,
      'allowedRadiusMetres': allowedRadiusMetres,
      'capturedAt': capturedAt.toUtc().toIso8601String(),
      'isMocked': isMocked,
    };
  }
}
