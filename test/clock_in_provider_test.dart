import 'package:flutter_test/flutter_test.dart';
import 'package:location_kit/location_kit.dart';

const _office = OfficeTarget(latitude: 37.7858340, longitude: -122.4064170);

void main() {
  test('clock-in stores one request and ignores a second tap', () async {
    final service = _CountingService(
      _reading(_office.latitude, _office.longitude, accuracy: 8),
    );
    final requests = <AttendanceRequest>[];
    final provider = ClockInProvider(
      service,
      office: _office,
      submitAttendance: (request) async {
        requests.add(request);
      },
    );

    await provider.loadLocation();
    expect(provider.canClockIn, isTrue);

    await provider.clockIn();
    final clockedInAt = provider.clockedInAt;

    await provider.clockIn();

    expect(provider.clockedInAt, clockedInAt);
    expect(requests, hasLength(1));
    expect(service.calls, 2);
    expect(requests.single.latitude, _office.latitude);
    expect(requests.single.longitude, _office.longitude);
    expect(requests.single.isMocked, isFalse);
    expect(provider.headline, 'You are clocked in');
    expect(provider.subtitle, contains('Clocked in at'));
  });

  test('a fresh fix outside the office is rejected', () async {
    final service = _ScriptedService([
      _reading(_office.latitude, _office.longitude, accuracy: 8),
      _reading(19.0760, 72.8777, accuracy: 8),
    ]);
    final provider = ClockInProvider(service, office: _office);

    await provider.loadLocation();
    expect(provider.canClockIn, isTrue);

    await provider.clockIn();

    expect(provider.clockedInAt, isNull);
    expect(provider.headline, 'You are not in office');
    expect(provider.rangeLabel, 'Out of Range');
  });

  test('gps disabled keeps clock-in unavailable', () async {
    final provider = ClockInProvider(_FailingService(), office: _office);

    await provider.loadLocation();

    expect(provider.canClockIn, isFalse);
    expect(provider.headline, 'Location is turned off');
    expect(provider.distanceText, '—');
  });
}

LocationModel _reading(
  double latitude,
  double longitude, {
  required double accuracy,
}) {
  return LocationModel(
    latitude: latitude,
    longitude: longitude,
    accuracy: accuracy,
    altitude: 216,
    speed: 0,
    timestamp: DateTime(2026, 11, 27, 9, 41),
  );
}

class _CountingService extends LocationService {
  _CountingService(this.reading);

  final LocationModel reading;
  var calls = 0;

  @override
  Future<LocationModel> getCurrentLocation() async {
    calls += 1;
    return reading;
  }
}

class _ScriptedService extends LocationService {
  _ScriptedService(this.readings);

  final List<LocationModel> readings;
  var index = 0;

  @override
  Future<LocationModel> getCurrentLocation() async {
    return readings[index++];
  }
}

class _FailingService extends LocationService {
  @override
  Future<LocationModel> getCurrentLocation() async {
    throw const LocationException(
      LocationFailure.serviceDisabled,
      'GPS is off',
    );
  }
}
