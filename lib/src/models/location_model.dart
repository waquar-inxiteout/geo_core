/// Why a location request failed. The UI uses this to choose a message
/// and, when it will help, a button that opens device settings.
enum LocationFailure {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  unavailable,
}

/// One GPS reading from the device. Values come from Geolocator.
class LocationModel {
  const LocationModel({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.altitude,
    required this.speed,
    required this.timestamp,
    this.isMocked = false,
  });

  final double latitude;
  final double longitude;

  /// Horizontal accuracy in meters.
  final double accuracy;

  /// Altitude in meters.
  final double altitude;

  /// Speed in meters per second. A negative value means the device
  /// did not report a speed.
  final double speed;

  final DateTime timestamp;

  /// True when the platform reports this fix as a mock location.
  final bool isMocked;

  String get latitudeText => latitude.toStringAsFixed(7);

  String get longitudeText => longitude.toStringAsFixed(7);

  String get latitudeDms => formatDms(latitude, isLatitude: true);

  String get longitudeDms => formatDms(longitude, isLatitude: false);

  String get accuracyText => '${accuracy.round()} m';

  String get altitudeText => '${altitude.toStringAsFixed(1)} m';

  String get speedText {
    if (speed < 0) {
      return '—';
    }
    return '${speed.toStringAsFixed(1)} m/s';
  }

  /// Example: `Updated 11:04 AM`.
  String get updatedLabel {
    final local = timestamp.toLocal();
    final hour24 = local.hour;
    final hour = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = hour24 >= 12 ? 'PM' : 'AM';
    return 'Updated $hour:$minute $period';
  }

  /// Converts decimal degrees to a hemisphere string such as `N 31°32'56.123`.
  static String formatDms(double decimal, {required bool isLatitude}) {
    final direction = isLatitude
        ? (decimal >= 0 ? 'N' : 'S')
        : (decimal >= 0 ? 'E' : 'W');

    final absolute = decimal.abs();
    var degrees = absolute.floor();
    final minutesFull = (absolute - degrees) * 60;
    var minutes = minutesFull.floor();
    var seconds = (minutesFull - minutes) * 60;

    if (seconds >= 59.9995) {
      seconds = 0;
      minutes += 1;
    }
    if (minutes >= 60) {
      minutes = 0;
      degrees += 1;
    }

    final secondsText = seconds.toStringAsFixed(3);
    return '$direction $degrees°$minutes\'$secondsText';
  }
}
