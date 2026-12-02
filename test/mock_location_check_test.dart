import 'package:flutter_test/flutter_test.dart';
import 'package:location_kit/location_kit.dart';

void main() {
  test('a normal fix is genuine', () {
    final result = checkMockLocation(isMocked: false);

    expect(result.verdict, LocationVerdict.genuine);
    expect(result.label, 'genuine');
    expect(result.reason, 'The device did not mark this GPS fix as mock.');
  });

  test('a mocked fix is suspicious and explains why', () {
    final result = checkMockLocation(isMocked: true);

    expect(result.verdict, LocationVerdict.suspicious);
    expect(result.label, 'suspicious');
    expect(result.isGenuine, isFalse);
    expect(result.reason, 'The device marked this GPS fix as a mock location.');
  });

  test('a mocked fix cannot be used to clock in', () async {
    const office = OfficeTarget(latitude: 37.7858340, longitude: -122.4064170);
    final provider = ClockInProvider(
      _MockedService(
        LocationModel(
          latitude: office.latitude,
          longitude: office.longitude,
          accuracy: 5,
          altitude: 10,
          speed: 0,
          timestamp: DateTime(2026, 12, 1, 16, 0),
          isMocked: true,
        ),
      ),
      office: office,
    );

    await provider.loadLocation();

    expect(provider.canClockIn, isFalse);
    expect(provider.headline, 'Mock location detected');
    expect(provider.subtitle, contains('mock location'));
    expect(provider.rangeLabel, 'Suspicious');

    await provider.clockIn();

    expect(provider.clockedInAt, isNull);
  });
}

class _MockedService extends LocationService {
  _MockedService(this.reading);

  final LocationModel reading;

  @override
  Future<LocationModel> getCurrentLocation() async {
    return reading;
  }
}
