import 'package:flutter/foundation.dart';

import '../models/attendance_request.dart';
import '../models/location_model.dart';
import '../office_target.dart';
import '../services/geofence_validator.dart';
import '../services/location_service.dart';
import '../services/mock_location_check.dart';
import '../utils/distance_calculator.dart';

/// Sends an [AttendanceRequest] to a backend that validates it independently.
typedef AttendanceSubmitter = Future<void> Function(AttendanceRequest request);

/// Clock-in state. The home screen keeps its own location provider.
class ClockInProvider extends ChangeNotifier {
  ClockInProvider(
    this._locationService, {
    required this.office,
    double? radiusMetres,
    double? maxAccuracyMetres,
    this.submitAttendance,
  }) : radiusMetres = radiusMetres ?? office.geofenceRadiusMetres,
       maxAccuracyMetres = maxAccuracyMetres ?? office.maxAccuracyMetres;

  final LocationService _locationService;
  final OfficeTarget office;
  final double radiusMetres;
  final double maxAccuracyMetres;
  final AttendanceSubmitter? submitAttendance;

  LocationModel? location;
  double? distanceMetres;
  LocationFailure? failure;
  bool isLoading = false;
  bool isClockingIn = false;
  DateTime? clockedInAt;
  AttendanceRequest? attendanceRequest;
  String? submitError;

  bool get canClockIn {
    if (clockedInAt != null || isLoading || isClockingIn) {
      return false;
    }
    return _check?.canClockIn ?? false;
  }

  String get headline {
    if (clockedInAt != null) {
      return 'You are clocked in';
    }
    if (isLoading && location == null) {
      return 'Checking your location';
    }
    switch (_reason) {
      case ClockInBlockReason.outsideRadius:
        return 'You are not in office';
      case ClockInBlockReason.accuracyTooLow:
        return 'GPS accuracy is too low';
      case ClockInBlockReason.mockLocation:
        return 'Mock location detected';
      case ClockInBlockReason.serviceDisabled:
        return 'Location is turned off';
      case ClockInBlockReason.permissionDenied:
        return 'Location permission needed';
      case ClockInBlockReason.permissionDeniedForever:
        return 'Location permission blocked';
      case ClockInBlockReason.timeout:
        return 'Location request timed out';
      case ClockInBlockReason.unavailable:
        return 'Location is unavailable';
      case ClockInBlockReason.none:
        return 'You are in the office';
      case null:
        return 'Checking your location';
    }
  }

  String get subtitle {
    if (clockedInAt != null) {
      return 'Clocked in at ${formatClockTime(clockedInAt!)}';
    }
    switch (_reason) {
      case ClockInBlockReason.outsideRadius:
        return 'Please visit the office to clock in';
      case ClockInBlockReason.accuracyTooLow:
        return 'Wait for a clearer GPS fix, then try again.';
      case ClockInBlockReason.mockLocation:
        return checkMockLocation(isMocked: true).reason;
      case ClockInBlockReason.serviceDisabled:
        return 'Turn on location services to clock in.';
      case ClockInBlockReason.permissionDenied:
        return 'Allow location access, then try again.';
      case ClockInBlockReason.permissionDeniedForever:
        return 'Enable location permission in app settings.';
      case ClockInBlockReason.timeout:
        return 'The GPS fix took too long. Try again outdoors.';
      case ClockInBlockReason.unavailable:
        return 'A location fix could not be read.';
      case ClockInBlockReason.none:
        return 'You can clock in now';
      case null:
        return 'Fetching your current position…';
    }
  }

  String get notice {
    if (submitError != null) {
      return submitError!;
    }
    if (clockedInAt != null) {
      return 'Your GPS coordinates were saved with this clock-in so a server can confirm them.';
    }
    if (_reason == ClockInBlockReason.outsideRadius) {
      return 'You can clock in only when you are at the office location.';
    }
    if (_reason == ClockInBlockReason.none) {
      return 'Clock in to record your arrival at the office.';
    }
    return subtitle;
  }

  String get distanceText {
    final metres = distanceMetres;
    if (metres == null) {
      return '—';
    }
    return formatDistance(metres);
  }

  String get currentLocationLabel {
    final reading = location;
    if (reading == null) {
      return 'Current location unavailable';
    }
    final latitude = reading.latitude.toStringAsFixed(5);
    final longitude = reading.longitude.toStringAsFixed(5);
    return 'Current location $latitude°, $longitude°';
  }

  String get rangeLabel {
    if (clockedInAt != null) {
      return 'Clocked In';
    }
    switch (_reason) {
      case ClockInBlockReason.outsideRadius:
        return 'Out of Range';
      case ClockInBlockReason.none:
        return 'In Range';
      case ClockInBlockReason.accuracyTooLow:
        return 'Low Accuracy';
      case ClockInBlockReason.mockLocation:
        return 'Suspicious';
      case ClockInBlockReason.serviceDisabled:
      case ClockInBlockReason.permissionDenied:
      case ClockInBlockReason.permissionDeniedForever:
      case ClockInBlockReason.timeout:
      case ClockInBlockReason.unavailable:
      case null:
        return 'Unavailable';
    }
  }

  bool get showSettingsAction {
    return _reason == ClockInBlockReason.serviceDisabled ||
        _reason == ClockInBlockReason.permissionDenied ||
        _reason == ClockInBlockReason.permissionDeniedForever;
  }

  String get buttonLabel {
    if (isClockingIn) {
      return 'Checking…';
    }
    if (clockedInAt != null) {
      return 'Clocked In';
    }
    return 'Clock In';
  }

  GeofenceCheck? get _check {
    final metres = distanceMetres;
    final reading = location;
    if (failure != null) {
      return GeofenceCheck.blocked(_reasonForFailure(failure!));
    }
    if (metres == null || reading == null) {
      return null;
    }
    if (checkMockLocation(isMocked: reading.isMocked).verdict ==
        LocationVerdict.suspicious) {
      return const GeofenceCheck.blocked(ClockInBlockReason.mockLocation);
    }
    return evaluateGeofence(
      distanceMetres: metres,
      accuracyMetres: reading.accuracy,
      radiusMetres: radiusMetres,
      maxAccuracyMetres: maxAccuracyMetres,
    );
  }

  ClockInBlockReason? get _reason => _check?.reason;

  Future<void> loadLocation() {
    return _readLocation(isClockInAttempt: false);
  }

  /// Reads a fresh fix, recalculates distance, and records attendance
  /// only when the user is still inside the office.
  Future<void> clockIn() async {
    if (clockedInAt != null || isClockingIn || isLoading) {
      return;
    }

    isClockingIn = true;
    submitError = null;
    notifyListeners();

    final reading = await _readLocation(isClockInAttempt: true);
    if (reading == null || clockedInAt != null) {
      isClockingIn = false;
      notifyListeners();
      return;
    }

    final mockCheck = checkMockLocation(isMocked: reading.isMocked);
    final result = evaluateGeofence(
      distanceMetres: distanceMetres!,
      accuracyMetres: reading.accuracy,
      radiusMetres: radiusMetres,
      maxAccuracyMetres: maxAccuracyMetres,
    );
    if (mockCheck.verdict == LocationVerdict.suspicious || !result.canClockIn) {
      isClockingIn = false;
      notifyListeners();
      return;
    }

    final request = AttendanceRequest(
      latitude: reading.latitude,
      longitude: reading.longitude,
      accuracyMetres: reading.accuracy,
      distanceFromOfficeMetres: distanceMetres!,
      officeLatitude: office.latitude,
      officeLongitude: office.longitude,
      allowedRadiusMetres: radiusMetres,
      capturedAt: reading.timestamp,
      isMocked: reading.isMocked,
    );

    try {
      await submitAttendance?.call(request);
      attendanceRequest = request;
      clockedInAt = reading.timestamp;
    } catch (_) {
      submitError =
          'The server did not accept this clock-in. Your coordinates were not confirmed.';
    } finally {
      isClockingIn = false;
      notifyListeners();
    }
  }

  Future<bool> openSuggestedSettings() {
    if (failure == LocationFailure.permissionDenied ||
        failure == LocationFailure.permissionDeniedForever) {
      return _locationService.openAppSettings();
    }
    return _locationService.openLocationSettings();
  }

  /// Returns the new reading, or null when location could not be read.
  Future<LocationModel?> _readLocation({required bool isClockInAttempt}) async {
    if (!isClockInAttempt) {
      isLoading = true;
      notifyListeners();
    }

    try {
      final reading = await _locationService.getCurrentLocation();
      location = reading;
      distanceMetres = calculateDistance(
        startLatitude: reading.latitude,
        startLongitude: reading.longitude,
        endLatitude: office.latitude,
        endLongitude: office.longitude,
      );
      failure = null;
      return reading;
    } on LocationException catch (error) {
      failure = error.failure;
      return null;
    } catch (_) {
      failure = LocationFailure.unavailable;
      return null;
    } finally {
      if (!isClockInAttempt) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  ClockInBlockReason _reasonForFailure(LocationFailure failure) {
    switch (failure) {
      case LocationFailure.serviceDisabled:
        return ClockInBlockReason.serviceDisabled;
      case LocationFailure.permissionDenied:
        return ClockInBlockReason.permissionDenied;
      case LocationFailure.permissionDeniedForever:
        return ClockInBlockReason.permissionDeniedForever;
      case LocationFailure.timeout:
        return ClockInBlockReason.timeout;
      case LocationFailure.unavailable:
        return ClockInBlockReason.unavailable;
    }
  }
}

String formatClockTime(DateTime time) {
  final local = time.toLocal();
  final hour24 = local.hour;
  final hour = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = hour24 >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $period';
}
