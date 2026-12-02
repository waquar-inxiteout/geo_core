# Office Check

A separate Flutter app that uses `location_kit`. It does not change the GPS Coordinates app.

The screen reads one GPS fix, shows the distance to `demoOffice` in `lib/main.dart`, and clocks in only when that fix is inside the geofence, accurate enough, and not marked as mock.

## Run

```bash
cd packages/location_kit/example
flutter pub get
flutter run
```

Change `demoOffice` in `lib/main.dart` to the office this app should use.
