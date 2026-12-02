import 'package:flutter_test/flutter_test.dart';
import 'package:location_kit/location_kit.dart';

const _office = OfficeTarget(latitude: 37.7858340, longitude: -122.4064170);

void main() {
  test('a successful refresh stores one office distance', () async {
    final provider = LocationProvider(
      _ScriptedLocationService([_reading(28.6139, 77.2090)]),
      office: _office,
    );

    await provider.refreshLocation();

    final expected = calculateDistance(
      startLatitude: 28.6139,
      startLongitude: 77.2090,
      endLatitude: _office.latitude,
      endLongitude: _office.longitude,
    );
    expect(provider.distanceFromOfficeMetres, closeTo(expected, 0.001));
    expect(provider.location?.latitude, 28.6139);
  });

  test('the next refresh replaces the distance', () async {
    final provider = LocationProvider(
      _ScriptedLocationService([
        _reading(28.6139, 77.2090),
        _reading(19.0760, 72.8777),
      ]),
      office: _office,
    );

    await provider.refreshLocation();
    final first = provider.distanceFromOfficeMetres;
    await provider.refreshLocation();

    expect(provider.distanceFromOfficeMetres, isNot(closeTo(first!, 1)));
    expect(provider.location?.latitude, 19.0760);
  });

  test('a failed refresh keeps the previous distance', () async {
    final provider = LocationProvider(_ThenFailService(), office: _office);

    await provider.refreshLocation();
    final distance = provider.distanceFromOfficeMetres;

    await provider.refreshLocation();

    expect(provider.failure, LocationFailure.unavailable);
    expect(provider.distanceFromOfficeMetres, distance);
    expect(provider.location, isNotNull);
  });
}

LocationModel _reading(double latitude, double longitude) {
  return LocationModel(
    latitude: latitude,
    longitude: longitude,
    accuracy: 5,
    altitude: 200,
    speed: 0,
    timestamp: DateTime(2026, 1, 1, 11, 19),
  );
}

class _ScriptedLocationService extends LocationService {
  _ScriptedLocationService(this._readings);

  final List<LocationModel> _readings;
  var _index = 0;

  @override
  Future<LocationModel> getCurrentLocation() async {
    return _readings[_index++];
  }
}

class _ThenFailService extends LocationService {
  var _calls = 0;

  @override
  Future<LocationModel> getCurrentLocation() async {
    _calls += 1;
    if (_calls == 1) {
      return _reading(28.6139, 77.2090);
    }
    throw const LocationException(
      LocationFailure.unavailable,
      'A location fix could not be read.',
    );
  }
}
