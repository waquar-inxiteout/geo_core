# location_kit

Reusable GPS, office-distance, geofence, and mock-location checks. Drop this package into any Flutter app. It does not include screens.

The GPS Coordinates app keeps its own copy of this logic. This package does not change that app.

## Add it to another app

From an app that sits next to the `geocore` folder:

```yaml
dependencies:
  location_kit:
    path: ../geocore/packages/location_kit
```

Then:

```bash
flutter pub get
```

Android needs `ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION`. iOS needs `NSLocationWhenInUseUsageDescription`.

## Use it

```dart
import 'package:location_kit/location_kit.dart';

const office = OfficeTarget(
  latitude: 37.7858340,
  longitude: -122.4064170,
  geofenceRadiusMetres: 100,
  maxAccuracyMetres: 50,
);

final service = LocationService();
final location = await service.getCurrentLocation();

final metres = calculateDistance(
  startLatitude: location.latitude,
  startLongitude: location.longitude,
  endLatitude: office.latitude,
  endLongitude: office.longitude,
);

final mock = checkMockLocation(isMocked: location.isMocked);
final gate = evaluateGeofence(
  distanceMetres: metres,
  accuracyMetres: location.accuracy,
  radiusMetres: office.geofenceRadiusMetres,
  maxAccuracyMetres: office.maxAccuracyMetres,
);

final allowed = mock.isGenuine && gate.canClockIn;
```

`LocationProvider` and `ClockInProvider` take the same `OfficeTarget`, so each app supplies its own office. `ClockInProvider.clockIn` reads a fresh fix and builds an `AttendanceRequest`. Send `request.toJson()` to a server and let the server repeat the distance and mock checks.

`checkMockLocation` returns `genuine` or `suspicious`:

- **genuine** — the device did not mark this GPS fix as mock.
- **suspicious** — the device marked this GPS fix as a mock location.

## Sample app

`example/` is a separate app named Office Check. It depends on this package with a path dependency and does not share code with the GPS Coordinates app.

```bash
cd packages/location_kit/example
flutter run
```

Change `demoOffice` in `example/lib/main.dart` before using it for a real office.

## Test

```bash
cd packages/location_kit
flutter test
```
