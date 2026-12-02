/// Why clock-in is blocked. [none] means the fix is inside the office
/// and accurate enough.
enum ClockInBlockReason {
  none,
  outsideRadius,
  accuracyTooLow,
  mockLocation,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  unavailable,
}

/// Result of comparing one GPS fix with the office geofence.
class GeofenceCheck {
  const GeofenceCheck({
    required this.isInsideRadius,
    required this.accuracyAcceptable,
    required this.canClockIn,
    required this.reason,
  });

  final bool isInsideRadius;
  final bool accuracyAcceptable;
  final bool canClockIn;
  final ClockInBlockReason reason;

  const GeofenceCheck.blocked(ClockInBlockReason reason)
    : this(
        isInsideRadius: false,
        accuracyAcceptable: false,
        canClockIn: false,
        reason: reason,
      );
}

/// Decides whether a fix is inside the office and accurate enough.
///
/// A point on the radius boundary counts as inside. This check is only
/// a local preview. A backend must repeat it with the raw coordinates.
GeofenceCheck evaluateGeofence({
  required double distanceMetres,
  required double accuracyMetres,
  required double radiusMetres,
  required double maxAccuracyMetres,
}) {
  final isInsideRadius = distanceMetres <= radiusMetres;
  final accuracyAcceptable =
      accuracyMetres >= 0 && accuracyMetres <= maxAccuracyMetres;

  if (!accuracyAcceptable) {
    return GeofenceCheck(
      isInsideRadius: isInsideRadius,
      accuracyAcceptable: false,
      canClockIn: false,
      reason: ClockInBlockReason.accuracyTooLow,
    );
  }

  if (!isInsideRadius) {
    return const GeofenceCheck(
      isInsideRadius: false,
      accuracyAcceptable: true,
      canClockIn: false,
      reason: ClockInBlockReason.outsideRadius,
    );
  }

  return const GeofenceCheck(
    isInsideRadius: true,
    accuracyAcceptable: true,
    canClockIn: true,
    reason: ClockInBlockReason.none,
  );
}
