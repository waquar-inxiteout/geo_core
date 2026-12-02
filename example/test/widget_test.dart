import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:location_kit/location_kit.dart';
import 'package:office_check/main.dart';

void main() {
  testWidgets('an office fix shows genuine and can clock in', (tester) async {
    tester.view.physicalSize = const Size(800, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = _FixedService(
      _reading(demoOffice.latitude, demoOffice.longitude, isMocked: false),
    );

    await tester.pumpWidget(OfficeCheckApp(locationService: service));
    await tester.pump();

    expect(find.text('Office Check'), findsOneWidget);
    expect(find.text('37.7858340'), findsOneWidget);
    expect(find.text('-122.4064170'), findsOneWidget);
    expect(find.text('genuine'), findsOneWidget);
    expect(find.text('0 m'), findsWidgets);
    expect(find.text('You are in the office'), findsOneWidget);
    expect(find.text('In Range'), findsOneWidget);

    await tester.tap(find.byKey(const Key('clockInButton')));
    await tester.pump();

    expect(find.text('You are clocked in'), findsOneWidget);
    expect(find.textContaining('Clocked in at'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.byKey(const Key('clockInButton')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a far fix stays out of range', (tester) async {
    await tester.pumpWidget(
      OfficeCheckApp(
        locationService: _FixedService(
          _reading(19.0760, 72.8777, isMocked: false),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('km'), findsWidgets);
    expect(find.text('You are not in office'), findsOneWidget);
    expect(find.text('Out of Range'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.byKey(const Key('clockInButton')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a mocked fix is suspicious and cannot clock in', (tester) async {
    await tester.pumpWidget(
      OfficeCheckApp(
        locationService: _FixedService(
          _reading(demoOffice.latitude, demoOffice.longitude, isMocked: true),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('suspicious'), findsOneWidget);
    expect(
      find.text('The device marked this GPS fix as a mock location.'),
      findsWidgets,
    );
    expect(find.text('Mock location detected'), findsOneWidget);
    expect(find.text('Suspicious'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.byKey(const Key('clockInButton')),
    );
    expect(button.onPressed, isNull);
  });
}

LocationModel _reading(
  double latitude,
  double longitude, {
  required bool isMocked,
}) {
  return LocationModel(
    latitude: latitude,
    longitude: longitude,
    accuracy: 8,
    altitude: 10,
    speed: 0,
    timestamp: DateTime(2026, 12, 2, 9, 30),
    isMocked: isMocked,
  );
}

class _FixedService extends LocationService {
  _FixedService(this.reading);

  final LocationModel reading;

  @override
  Future<LocationModel> getCurrentLocation() async {
    return reading;
  }
}
