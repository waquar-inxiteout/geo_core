import 'package:flutter/material.dart';
import 'package:location_kit/location_kit.dart';
import 'package:provider/provider.dart';

/// Demo office. Change these numbers for the office this app should use.
const demoOffice = OfficeTarget(
  latitude: 37.7858340,
  longitude: -122.4064170,
  geofenceRadiusMetres: 100,
  maxAccuracyMetres: 50,
);

void main() {
  runApp(OfficeCheckApp());
}

/// A separate app from GPS Coordinates. It only talks to location_kit.
class OfficeCheckApp extends StatelessWidget {
  OfficeCheckApp({super.key, LocationService? locationService})
    : locationService = locationService ?? LocationService();

  final LocationService locationService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              LocationProvider(locationService, office: demoOffice)
                ..refreshLocation(),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              ClockInProvider(locationService, office: demoOffice)
                ..loadLocation(),
        ),
      ],
      child: MaterialApp(
        title: 'Office Check',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
          useMaterial3: true,
        ),
        home: const OfficeCheckScreen(),
      ),
    );
  }
}

class OfficeCheckScreen extends StatelessWidget {
  const OfficeCheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final location = context.watch<LocationProvider>();
    final clockIn = context.watch<ClockInProvider>();
    final reading = location.location;
    final mock = location.mockLocationCheck;

    return Scaffold(
      appBar: AppBar(title: const Text('Office Check')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Office ${demoOffice.label}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Within ${demoOffice.geofenceRadiusMetres.round()} m, '
              'accuracy ${demoOffice.maxAccuracyMetres.round()} m or better.',
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(location.headerMessage),
                    const SizedBox(height: 12),
                    _Line('Latitude', reading?.latitudeText ?? '—'),
                    _Line('Longitude', reading?.longitudeText ?? '—'),
                    _Line('Accuracy', reading?.accuracyText ?? '—'),
                    _Line('Distance', location.distanceText),
                    _Line('Mock check', mock?.label ?? '—'),
                    if (mock != null) ...[
                      const SizedBox(height: 8),
                      Text(mock.reason),
                    ],
                    if (location.errorMessage != null) ...[
                      const SizedBox(height: 8),
                      Text(location.errorMessage!),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: location.isLoading
                          ? null
                          : location.refreshLocation,
                      child: Text(
                        location.isLoading ? 'Refreshing…' : 'Refresh',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clockIn.headline,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(clockIn.subtitle),
                    const SizedBox(height: 12),
                    _Line('Range', clockIn.rangeLabel),
                    _Line('Distance', clockIn.distanceText),
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('clockInButton'),
                      onPressed: clockIn.canClockIn ? clockIn.clockIn : null,
                      child: Text(clockIn.buttonLabel),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text(label)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
