import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../models/location_model.dart';

/// A location error with a short explanation for the user.
class LocationException implements Exception {
  const LocationException(this.failure, this.message);

  final LocationFailure failure;
  final String message;

  @override
  String toString() => message;
}

/// Foreground GPS helper. This app does not track location in the background.
class LocationService {
  static const Duration _timeout = Duration(seconds: 15);

  /// Checks GPS and permission, then reads the current position.
  Future<LocationModel> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException(
        LocationFailure.serviceDisabled,
        'Turn on location services, then tap Refresh Location.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const LocationException(
        LocationFailure.permissionDenied,
        'Allow location access to see your coordinates. Tap Refresh Location to ask again.',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        LocationFailure.permissionDeniedForever,
        'Location access is blocked. Enable it for this app in settings, then tap Refresh Location.',
      );
    }

    if (permission == LocationPermission.unableToDetermine) {
      throw const LocationException(
        LocationFailure.unavailable,
        'Location permission could not be determined on this device.',
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: _timeout,
        ),
      );
      return LocationModel(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        altitude: position.altitude,
        speed: position.speed,
        timestamp: position.timestamp,
        isMocked: position.isMocked,
      );
    } on TimeoutException {
      throw const LocationException(
        LocationFailure.timeout,
        'The GPS fix took too long. Move to an open area, then try again.',
      );
    } on LocationServiceDisabledException {
      throw const LocationException(
        LocationFailure.serviceDisabled,
        'Turn on location services, then tap Refresh Location.',
      );
    } on PermissionDeniedException {
      throw const LocationException(
        LocationFailure.permissionDenied,
        'Allow location access to see your coordinates. Tap Refresh Location to ask again.',
      );
    } catch (_) {
      throw const LocationException(
        LocationFailure.unavailable,
        'A location fix could not be read. Check GPS and try again.',
      );
    }
  }

  Future<bool> openLocationSettings() {
    return Geolocator.openLocationSettings();
  }

  Future<bool> openAppSettings() {
    return Geolocator.openAppSettings();
  }
}
