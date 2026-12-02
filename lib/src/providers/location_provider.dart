import 'package:flutter/foundation.dart';

import '../models/location_model.dart';
import '../office_target.dart';
import '../services/location_service.dart';
import '../services/mock_location_check.dart';
import '../utils/distance_calculator.dart';

/// Holds the latest GPS reading plus loading and error state.
class LocationProvider extends ChangeNotifier {
  LocationProvider(this._locationService, {required this.office});

  final LocationService _locationService;
  final OfficeTarget office;

  LocationModel? location;

  /// Metres from [location] to [office]. Null until a fix arrives.
  double? distanceFromOfficeMetres;

  bool isLoading = false;
  String? errorMessage;
  LocationFailure? failure;

  String get distanceText {
    final metres = distanceFromOfficeMetres;
    if (metres == null) {
      return '—';
    }
    return formatDistance(metres);
  }

  String get distanceSubtitle {
    final metres = distanceFromOfficeMetres;
    if (metres == null) {
      return 'Waiting for a GPS fix';
    }
    return '${formatDistance(metres)} from office';
  }

  String get distanceUnitLabel {
    final metres = distanceFromOfficeMetres;
    if (metres == null) {
      return '—';
    }
    return distanceUnitName(metres);
  }

  bool get isSearching => isLoading && location == null;

  /// Mock-location verdict for the current fix, or null before a fix arrives.
  MockLocationResult? get mockLocationCheck {
    final reading = location;
    if (reading == null) {
      return null;
    }
    return checkMockLocation(isMocked: reading.isMocked);
  }

  String get headerMessage {
    if (isSearching) {
      return 'Fetching current location…';
    }
    if (isLoading) {
      return 'Updating current location…';
    }
    if (failure != null) {
      return _shortFailure;
    }
    if (location != null) {
      return location!.updatedLabel;
    }
    return 'Waiting for GPS';
  }

  String get statusValue {
    if (isSearching) {
      return 'Searching';
    }
    if (isLoading) {
      return 'Updating';
    }
    switch (failure) {
      case LocationFailure.serviceDisabled:
        return 'GPS off';
      case LocationFailure.permissionDenied:
        return 'Denied';
      case LocationFailure.permissionDeniedForever:
        return 'Blocked';
      case LocationFailure.timeout:
        return 'Timeout';
      case LocationFailure.unavailable:
        return 'No signal';
      case null:
        return location == null ? 'Waiting' : 'Active';
    }
  }

  String? get errorTitle {
    switch (failure) {
      case LocationFailure.serviceDisabled:
        return 'GPS is off';
      case LocationFailure.permissionDenied:
        return 'Permission denied';
      case LocationFailure.permissionDeniedForever:
        return 'Permission blocked';
      case LocationFailure.timeout:
        return 'Request timed out';
      case LocationFailure.unavailable:
        return 'Location unavailable';
      case null:
        return null;
    }
  }

  /// Label for the settings button, or null when settings will not help.
  String? get settingsActionLabel {
    switch (failure) {
      case LocationFailure.serviceDisabled:
        return 'Open location settings';
      case LocationFailure.permissionDenied:
      case LocationFailure.permissionDeniedForever:
        return 'Open app settings';
      case LocationFailure.timeout:
      case LocationFailure.unavailable:
      case null:
        return null;
    }
  }

  String get _shortFailure {
    switch (failure) {
      case LocationFailure.serviceDisabled:
        return 'GPS is turned off';
      case LocationFailure.permissionDenied:
        return 'Location permission denied';
      case LocationFailure.permissionDeniedForever:
        return 'Location permission blocked';
      case LocationFailure.timeout:
        return 'Location request timed out';
      case LocationFailure.unavailable:
        return 'Location is unavailable';
      case null:
        return 'Waiting for GPS';
    }
  }

  /// Loads a new GPS fix. Keeps the previous reading on screen until
  /// a newer one arrives.
  Future<void> refreshLocation() async {
    if (isLoading) {
      return;
    }

    isLoading = true;
    errorMessage = null;
    failure = null;
    notifyListeners();

    try {
      final reading = await _locationService.getCurrentLocation();
      location = reading;
      distanceFromOfficeMetres = calculateDistance(
        startLatitude: reading.latitude,
        startLongitude: reading.longitude,
        endLatitude: office.latitude,
        endLongitude: office.longitude,
      );
      errorMessage = null;
      failure = null;
    } on LocationException catch (error) {
      errorMessage = error.message;
      failure = error.failure;
    } catch (_) {
      errorMessage =
          'A location fix could not be read. Check GPS and try again.';
      failure = LocationFailure.unavailable;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> openLocationSettings() {
    return _locationService.openLocationSettings();
  }

  Future<bool> openAppSettings() {
    return _locationService.openAppSettings();
  }

  /// Opens location settings or app settings, depending on the error.
  Future<bool> openSuggestedSettings() {
    if (failure == LocationFailure.permissionDenied ||
        failure == LocationFailure.permissionDeniedForever) {
      return openAppSettings();
    }
    return openLocationSettings();
  }
}
